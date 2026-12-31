const functions = require("firebase-functions");
const admin = require("firebase-admin");
admin.initializeApp();

/**
 * Trigger: On any update inside rideRequests/{tripId}.
 * Target: Notify the User if the Driver Accepted, Arrived, or Started Trip.
 */
exports.notifyUserOnTripUpdate = functions.database.ref("/rideRequests/{tripId}")
    .onUpdate(async (change, context) => {
      const beforeData = change.before.val();
      const afterData = change.after.val();

      // Only notify if status changed
      if (beforeData.status === afterData.status) {
        return null; // Do nothing if status is the same
      }

      const riderId = afterData.riderId;
      const driverName = afterData.driver_details?.driver_name || "Driver";
      const status = afterData.status; // 'accepted', 'arrived', 'tripStarted'
      
      let title = "";
      let body = "";

      if (status === "accepted") {
        title = "Ride Accepted! 🚕";
        body = `${driverName} is on their way to pick you up.`;
      } else if (status === "arrived") {
        title = "Driver Arrived 📍";
        body = `${driverName} has arrived at your pickup location.`;
      } else {
        return null; // Ignore other states for this notification
      }

      // 1. Fetch User's FCM Token
      const userSnap = await admin.database().ref(`/users/${riderId}`).once("value");
      const userToken = userSnap.val()?.fcmToken;

      if (!userToken) {
        console.log(`No FCM Token found for user ${riderId}`);
        return null;
      }

      // 2. Prepare payload
      const payload = {
        notification: {
          title: title,
          body: body,
          sound: "default",
        },
        data: {
          tripId: context.params.tripId,
          click_action: "FLUTTER_NOTIFICATION_CLICK",
        },
      };

      // 3. Send Notification via Firebase Cloud Messaging
      return admin.messaging().sendToDevice(userToken, payload)
          .then((response) => {
            console.log("Successfully sent message:", response);
          })
          .catch((error) => {
            console.error("Error sending message:", error);
          });
    });

/**
 * Trigger: On a new message node added in rideRequests/{tripId}/messages/{msgId}
 * Target: Notify the receiver (User/Driver) depending on senderType.
 */
exports.notifyOnNewChatMessage = functions.database.ref("/rideRequests/{tripId}/messages/{msgId}")
    .onCreate(async (snapshot, context) => {
      const messageData = snapshot.val();
      const tripId = context.params.tripId;

      const senderType = messageData.senderType; // 'driver' or 'rider'
      const msgText = messageData.text;

      // 1. Fetch Trip details to know who is who
      const tripSnap = await admin.database().ref(`/rideRequests/${tripId}`).once("value");
      const tripData = tripSnap.val();

      if (!tripData) return null;

      let targetId = "";
      let title = "";

      // If Driver sent it, target is Rider
      if (senderType === "driver") {
        targetId = tripData.riderId;
        title = "New Message from Driver 💬";
      } 
      // If Rider sent it, target is Driver
      else if (senderType === "rider") {
        targetId = tripData.driverId;
        title = "New Message from Rider 💬";
      } else {
        return null;
      }

      if (!targetId) return null;

      // 2. Resolve Target Token (Can be from users/ or drivers/ based on target type)
      let targetSnap = await admin.database().ref(`/users/${targetId}`).once("value");
      if (!targetSnap.exists()) {
        targetSnap = await admin.database().ref(`/drivers/${targetId}`).once("value");
      }
      
      const targetToken = targetSnap.val()?.fcmToken;
      if (!targetToken) {
        console.log(`No FCM token for target ${targetId}`);
        return null;
      }

      const payload = {
        notification: {
          title: title,
          body: msgText,
        },
        data: {
          tripId: tripId,
          type: "chat_message",
        },
      };

      return admin.messaging().sendToDevice(targetToken, payload);
    });
