const functions = require('firebase-functions');
const admin = require('firebase-admin');
admin.initializeApp();

const db = admin.database();

// Send notification to drivers when a new request is created
exports.sendDriverNotification = functions.database.ref('/rideRequests/{requestId}')
    .onCreate(async (snapshot, context) => {
        const request = snapshot.val();
        const officeId = request.officeId;

        // Find drivers in this office
        const driversSnapshot = await db.ref('users').orderByChild('officeId').equalTo(officeId).once('value');
        const drivers = driversSnapshot.val();

        if (!drivers) return null;

        const tokens = [];
        for (const uid in drivers) {
            if (drivers[uid].role === 'driver' && drivers[uid].fcmToken) {
                tokens.push(drivers[uid].fcmToken);
            }
        }

        if (tokens.length === 0) return null;

        const payload = {
            notification: {
                title: 'New Ride Request',
                body: `From: ${request.pickupAddress}`,
            },
            data: {
                requestId: context.params.requestId,
                type: 'NEW_REQUEST'
            }
        };

        return admin.messaging().sendToDevice(tokens, payload);
    });

// Handle bid selection
exports.selectBestBid = functions.https.onCall(async (data, context) => {
    const { requestId, driverId, price } = data;
    
    await db.ref(`rideRequests/${requestId}`).update({
        driverId: driverId,
        finalPrice: price,
        status: 'assigned'
    });

    // Notify driver
    const driverSnapshot = await db.ref(`users/${driverId}`).once('value');
    const driver = driverSnapshot.val();

    if (driver && driver.fcmToken) {
        await admin.messaging().sendToDevice(driver.fcmToken, {
            notification: {
                title: 'You were assigned!',
                body: 'A rider has selected your bid.',
            },
            data: {
                requestId: requestId,
                type: 'ASSIGNED'
            }
        });
    }

    return { success: true };
});

// Calculate suggested price (simplified)
exports.calculatePrice = functions.https.onCall((data, context) => {
    const { distance } = data; // in km
    const baseFare = 5.0;
    const perKm = 2.0;
    const price = baseFare + (distance * perKm);
    return { price: Math.round(price * 100) / 100 };
});

// Automatically assign driver based on lowest bid or fastest ETA
exports.assignDriverAutomatically = functions.https.onCall(async (data, context) => {
    const { requestId, criteria } = data; // criteria: 'price' or 'eta'
    
    const bidsSnapshot = await db.ref(`rideRequests/${requestId}/bids`).once('value');
    const bids = bidsSnapshot.val();
    
    if (!bids) return { success: false, error: 'No bids found' };

    let bestBid = null;
    for (const id in bids) {
        if (!bestBid) {
            bestBid = bids[id];
            continue;
        }
        if (criteria === 'price' && bids[id].price < bestBid.price) {
            bestBid = bids[id];
        } else if (criteria === 'eta' && parseInt(bids[id].eta) < parseInt(bestBid.eta)) {
            bestBid = bids[id];
        }
    }

    if (bestBid) {
        await db.ref(`rideRequests/${requestId}`).update({
            driverId: bestBid.driverId,
            finalPrice: bestBid.price,
            status: 'assigned'
        });
        return { success: true, driverId: bestBid.driverId };
    }

    return { success: false };
});

// Safely end trip and save history
exports.endTripSafely = functions.database.ref('/rideRequests/{requestId}/status')
    .onUpdate(async (change, context) => {
        const newStatus = change.after.val();
        if (newStatus === 'completed') {
            const requestSnapshot = await db.ref(`rideRequests/${context.params.requestId}`).once('value');
            const request = requestSnapshot.val();
            
            // Save to trips history
            await db.ref(`trips/${context.params.requestId}`).set({
                ...request,
                completedAt: admin.database.ServerValue.TIMESTAMP
            });
            
            // Mark driver as available (remove from busy status if implemented)
            // ...
        }
    });
