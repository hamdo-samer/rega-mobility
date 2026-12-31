import crypto from "node:crypto";
import process from "node:process";
import admin from "firebase-admin";

const projectId = process.env.GCLOUD_PROJECT || "demo-ride-local";
process.env.FIREBASE_DATABASE_EMULATOR_HOST ??= "127.0.0.1:9000";

admin.initializeApp({
  projectId,
  databaseURL: `http://${process.env.FIREBASE_DATABASE_EMULATOR_HOST}?ns=${projectId}-default-rtdb`,
});

const db = admin.database();
const runId = `e2e_${Date.now()}`;
const locale = "ar-SA";
const riderUid = `${runId}_rider`;
const driverUid = `${runId}_driver`;
const adminUid = `${runId}_admin`;
const vatRate = 0.15;
const commissionRate = 0.25;

function assert(condition, message) {
  if (!condition) {
    throw new Error(message);
  }
}

function withTimeout(promise, message, timeoutMs = 15000) {
  return Promise.race([
    promise,
    new Promise((_, reject) => {
      setTimeout(() => reject(new Error(message)), timeoutMs);
    }),
  ]);
}

function invoiceNumber({ rideId, issuedAtIso, fareAmount, commissionAmount }) {
  const seed = [
    "REGA Technologies",
    "TAX-ID-PENDING",
    rideId,
    issuedAtIso,
    fareAmount.toFixed(2),
    commissionAmount.toFixed(2),
  ].join("|");
  const digest = crypto.createHash("sha256").update(seed).digest("hex").slice(0, 16).toUpperCase();
  const sequence = issuedAtIso.replace(/\D/g, "").slice(0, 14);
  return `REGA-${sequence}-${digest}`;
}

async function setObject(path, value) {
  await db.ref(path).set(value);
}

async function getObject(path) {
  return (await db.ref(path).get()).val();
}

async function seedIdentities() {
  await setObject("admin_finance", {
    platformCommissionBalance: 0,
    platformCommissionDue: 0,
  });

  await setObject(`admins/${adminUid}`, {
    enabled: true,
    role: "owner",
    email: "contact@example.invalid",
  });

  await setObject(`allUsers/${riderUid}`, {
    id: riderUid,
    name: "Beta Rider",
    phone: "+15550100100",
    email: "contact@example.invalid",
    wallet_balance: 1000,
    locale,
  });

  await setObject(`allDrivers/${driverUid}`, {
    id: driverUid,
    name: "Beta Driver",
    phone: "+15550100100",
    email: "contact@example.invalid",
    carType: "CarX",
    carModel: "REGA Test Sedan",
    carColor: "Black",
    carNumber: "BETA-25",
    status: "approved",
    verificationStatus: "approved",
    walletBalance: 100,
    earnings: 0,
    locale,
  });

  await setObject(`liveDrivers/${driverUid}`, {
    g: "sxr",
    l: [24.7136, 46.6753],
  });
}

function numberAt(object, key) {
  return Number(object?.[key] ?? 0);
}

function assertMoney(actual, expected, message) {
  const roundedActual = Number(Number(actual).toFixed(2));
  const roundedExpected = Number(Number(expected).toFixed(2));
  assert(
    roundedActual === roundedExpected,
    `${message}. Expected ${roundedExpected}, got ${roundedActual}.`,
  );
}

async function createRide({ rideId, fareAmount }) {
  await setObject(`rideRequests/${rideId}`, {
    tripID: rideId,
    userID: riderUid,
    driverID: "waiting",
    status: "waiting",
    pickUpAddress: "Riyadh Beta Pickup",
    dropOffAddress: "Riyadh Beta Dropoff",
    locale,
    pickUpLatLng: { latitude: 24.7136, longitude: 46.6753 },
    dropOffLatLng: { latitude: 24.7743, longitude: 46.7386 },
    fareAmount,
    createdAt: admin.database.ServerValue.TIMESTAMP,
  });
}

async function dispatchRide(rideId) {
  await db.ref().update({
    [`allDrivers/${driverUid}/newRideStatus`]: rideId,
    [`rideRequests/${rideId}/dispatch/status`]: "sent",
    [`rideRequests/${rideId}/dispatch/driverID`]: driverUid,
  });
}

async function acceptRide(rideId) {
  const rideRef = db.ref(`rideRequests/${rideId}`);
  const before = (await rideRef.get()).val();
  assert(before?.driverID === "waiting", `Ride ${rideId} is not waiting before accept.`);

  const result = await rideRef.transaction((ride) => {
    if (!ride) {
      return ride;
    }

    if (ride.driverID !== "waiting") {
      return ride;
    }

    return {
      ...ride,
      driverID: driverUid,
      status: "accepted",
      acceptedAt: Date.now(),
    };
  });

  assert(result.committed, `Ride ${rideId} was not accepted transactionally.`);
  const after = result.snapshot.val();
  assert(after?.driverID === driverUid && after?.status === "accepted", `Ride ${rideId} accept transaction did not set the driver.`);
  await setObject(`allDrivers/${driverUid}/newRideStatus`, "accepted");
}

async function completeRide(rideId) {
  const ride = await getObject(`rideRequests/${rideId}`);
  const fareAmount = Number(ride.fareAmount);
  const commissionAmount = Number((fareAmount * commissionRate).toFixed(2));
  const driver = await getObject(`allDrivers/${driverUid}`);
  const currentBalance = Number(driver.walletBalance || 0);
  const commissionStatus = currentBalance >= commissionAmount ? "paid" : "due";
  const nextBalance = commissionStatus === "paid" ? Number((currentBalance - commissionAmount).toFixed(2)) : currentBalance;
  const issuedAtIso = new Date().toISOString();
  const vatAmount = Number((fareAmount * vatRate).toFixed(2));
  const invoice = {
    companyName: "REGA Technologies",
    taxRegistrationNumber: "TAX-ID-PENDING",
    invoiceNumber: invoiceNumber({ rideId, issuedAtIso, fareAmount, commissionAmount }),
    issuedAt: issuedAtIso,
    vatRate,
    vatAmount,
    totalWithVat: Number((fareAmount + vatAmount).toFixed(2)),
    fareAmount,
    commissionRate,
    commissionAmount,
    commissionStatus,
    riderUid,
    driverUid,
    locale,
  };

  await db.ref().update({
    [`rideRequests/${rideId}/status`]: "ended",
    [`rideRequests/${rideId}/endedAt`]: admin.database.ServerValue.TIMESTAMP,
    [`allDrivers/${driverUid}/walletBalance`]: nextBalance,
    [`allDrivers/${driverUid}/earnings`]: Number((Number(driver.earnings || 0) + fareAmount).toFixed(2)),
    [`platform_commissions/${rideId}`]: {
      rideId,
      driverId: driverUid,
      riderId: riderUid,
      amount: commissionAmount,
      rate: commissionRate,
      status: commissionStatus,
      createdAt: admin.database.ServerValue.TIMESTAMP,
    },
    [`invoices/${rideId}`]: invoice,
    "admin_finance/platformCommissionBalance": admin.database.ServerValue.increment(
      commissionStatus === "paid" ? commissionAmount : 0,
    ),
    "admin_finance/platformCommissionDue": admin.database.ServerValue.increment(
      commissionStatus === "due" ? commissionAmount : 0,
    ),
  });

  return invoice;
}

async function run() {
  console.log(`REGA Emulator E2E started: ${runId}`);
  await withTimeout(
    db.ref("/").get(),
    `Realtime Database emulator is not reachable at ${process.env.FIREBASE_DATABASE_EMULATOR_HOST}. Run npm run emulator:e2e:commission.`,
  );
  await seedIdentities();

  const paidRideId = `${runId}_paid_ride`;
  await createRide({ rideId: paidRideId, fareAmount: 80 });
  await dispatchRide(paidRideId);
  await acceptRide(paidRideId);
  const paidInvoice = await completeRide(paidRideId);
  assert(paidInvoice.commissionAmount === 20, "Paid ride commission must be 25%.");
  assert(paidInvoice.commissionStatus === "paid", "Paid ride commission should settle from wallet.");

  const dueRideId = `${runId}_due_ride`;
  await createRide({ rideId: dueRideId, fareAmount: 500 });
  await dispatchRide(dueRideId);
  await acceptRide(dueRideId);
  const dueInvoice = await completeRide(dueRideId);
  assert(dueInvoice.commissionAmount === 125, "Due ride commission must be 25%.");
  assert(dueInvoice.commissionStatus === "due", "Large commission should become due when wallet is insufficient.");

  const driver = await getObject(`allDrivers/${driverUid}`);
  const finance = await getObject("admin_finance");
  assertMoney(driver.walletBalance, 80, "Driver wallet should only lose the paid commission");
  assertMoney(numberAt(finance, "platformCommissionBalance"), 20, "Admin paid commission balance mismatch");
  assertMoney(numberAt(finance, "platformCommissionDue"), 125, "Admin due commission balance mismatch");
  assert(/^REGA-\d{14}-[A-F0-9]{16}$/.test(paidInvoice.invoiceNumber), "Invoice number format is invalid.");
  assert(paidInvoice.vatAmount === 12, "VAT calculation mismatch for paid ride.");

  console.log("REGA localized e2e passed: Rider -> Admin verification -> Online -> Dispatch -> Accept -> CompleteRide -> 25% commission -> Tax invoice.");
  console.log(JSON.stringify({ runId, locale, paidInvoice: paidInvoice.invoiceNumber, dueInvoice: dueInvoice.invoiceNumber }, null, 2));
}

run()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error("REGA Emulator E2E failed.");
    console.error(error);
    process.exit(1);
  });
