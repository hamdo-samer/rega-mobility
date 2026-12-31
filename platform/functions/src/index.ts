import { initializeApp } from "firebase-admin/app";
import { getAuth } from "firebase-admin/auth";
import { getDatabase, ServerValue } from "firebase-admin/database";
import { getMessaging } from "firebase-admin/messaging";
import { onCall, HttpsError } from "firebase-functions/v2/https";
import { setGlobalOptions } from "firebase-functions/v2/options";

initializeApp();
setGlobalOptions({
  region: "europe-west1",
  maxInstances: 20,
});

type AdminRole = "owner" | "operations" | "finance" | "support";
type RideStatus =
  | "new"
  | "waiting"
  | "accepted"
  | "arrived"
  | "ontrip"
  | "ended"
  | "cancelled"
  | "timeout";

interface CallableContext {
  auth?: {
    uid: string;
    token: Record<string, unknown>;
  };
  app?: unknown;
}

interface FareInput {
  distanceMeters: number;
  durationSeconds: number;
  carType: string;
}

const db = getDatabase();
const auth = getAuth();
const defaultPlatformCommissionRate = 0.25;
const driverDocumentTypes = new Set([
  "license",
  "identity",
  "vehicle_registration",
  "vehicle_photo",
  "insurance",
]);

function requireAuth(context: CallableContext): string {
  if (!context.auth?.uid) {
    throw new HttpsError("unauthenticated", "Authentication is required.");
  }
  if (!context.app) {
    throw new HttpsError("failed-precondition", "Firebase App Check is required.");
  }
  return context.auth.uid;
}

function requireSignedIn(context: CallableContext): string {
  if (!context.auth?.uid) {
    throw new HttpsError("unauthenticated", "Authentication is required.");
  }
  return context.auth.uid;
}

function asString(value: unknown, field: string): string {
  if (typeof value !== "string" || value.trim().length === 0) {
    throw new HttpsError("invalid-argument", `${field} must be a non-empty string.`);
  }
  return value.trim();
}

function asOptionalString(value: unknown): string | undefined {
  return typeof value === "string" && value.trim().length > 0 ? value.trim() : undefined;
}

function asNumber(value: unknown, field: string): number {
  if (typeof value !== "number" || !Number.isFinite(value)) {
    throw new HttpsError("invalid-argument", `${field} must be a finite number.`);
  }
  return value;
}

function asOptionalNumber(value: unknown): number | undefined {
  if (value === undefined || value === null || value === "") {
    return undefined;
  }
  const parsed = typeof value === "number" ? value : Number(value);
  return Number.isFinite(parsed) ? parsed : undefined;
}

function asPositiveAmount(value: unknown, field: string): number {
  const amount = asNumber(value, field);
  if (amount <= 0) {
    throw new HttpsError("invalid-argument", `${field} must be greater than zero.`);
  }
  return Number(amount.toFixed(2));
}

function moneyValue(value: unknown, field: string): number {
  const parsed = typeof value === "number"
    ? value
    : Number(String(value ?? "").replace(/[^0-9.-]/g, ""));
  if (!Number.isFinite(parsed) || parsed <= 0) {
    throw new HttpsError("failed-precondition", `${field} must be a positive amount.`);
  }
  return Number(parsed.toFixed(2));
}

function asOptionalRecord(value: unknown): Record<string, unknown> | undefined {
  return typeof value === "object" && value !== null && !Array.isArray(value)
    ? (value as Record<string, unknown>)
    : undefined;
}

function isAdminRole(value: unknown): value is AdminRole {
  return value === "owner" || value === "operations" || value === "finance" || value === "support";
}

function getClaimAdminRole(token?: Record<string, unknown>): AdminRole | null {
  if (!token) {
    return null;
  }
  const enabled = token.admin === true || token.adminEnabled === true;
  const role = token.adminRole;
  return enabled && isAdminRole(role) ? role : null;
}

async function getAdminRole(uid: string, token?: Record<string, unknown>): Promise<AdminRole | null> {
  const claimRole = getClaimAdminRole(token);
  if (claimRole) {
    return claimRole;
  }
  const snap = await db.ref(`admins/${uid}`).get();
  const value = snap.val() as { enabled?: boolean; role?: AdminRole } | null;
  if (!value?.enabled) {
    return null;
  }
  return value.role ?? "support";
}

async function requireAdmin(
  uid: string,
  roles: AdminRole[] = ["owner"],
  token?: Record<string, unknown>,
): Promise<AdminRole> {
  const role = await getAdminRole(uid, token);
  if (!role || (!roles.includes(role) && role !== "owner")) {
    throw new HttpsError("permission-denied", "Admin permission is required.");
  }
  return role;
}

async function writeAdminClaims(targetUid: string, enabled: boolean, role: AdminRole): Promise<void> {
  await auth.setCustomUserClaims(targetUid, enabled ? {
    admin: true,
    adminEnabled: true,
    adminRole: role,
  } : {
    admin: false,
    adminEnabled: false,
  });
}

async function auditLog(
  actorUid: string,
  action: string,
  targetPath: string,
  details: Record<string, unknown> = {},
): Promise<void> {
  await db.ref("admin_logs").push({
    actorUid,
    action,
    targetPath,
    details,
    createdAt: ServerValue.TIMESTAMP,
  });
}

function calculateFareAmount(input: FareInput): number {
  const carMultipliers: Record<string, number> = {
    CarX: 1,
    CarXL: 1.35,
    CarSUV: 1.55,
    SportsCar: 2.25,
  };
  const baseFare = 2.5;
  const perKm = 0.85;
  const perMinute = 0.18;
  const multiplier = carMultipliers[input.carType] ?? 1;
  const kilometers = Math.max(input.distanceMeters, 0) / 1000;
  const minutes = Math.max(input.durationSeconds, 0) / 60;
  return Number(((baseFare + kilometers * perKm + minutes * perMinute) * multiplier).toFixed(2));
}

async function getPlatformCommissionRate(): Promise<number> {
  const snap = await db.ref("pricing_config/platformCommissionRate").get();
  const configured = Number(snap.val());
  if (Number.isFinite(configured) && configured >= 0 && configured <= 0.9) {
    return Number(configured.toFixed(4));
  }
  return defaultPlatformCommissionRate;
}

async function getMaxDriverCommissionDebt(): Promise<number> {
  const snap = await db.ref("pricing_config/maxDriverCommissionDebt").get();
  const configured = Number(snap.val());
  if (Number.isFinite(configured) && configured >= 0) {
    return Number(configured.toFixed(2));
  }
  return 100;
}

async function settleDriverCommission(
  rideId: string,
  driverId: string,
  fareAmount: number,
  paidAt: object | number = ServerValue.TIMESTAMP,
): Promise<{ rate: number; commissionAmount: number; status: string }> {
  const commissionRate = await getPlatformCommissionRate();
  const commissionAmount = Number((fareAmount * commissionRate).toFixed(2));
  if (commissionAmount <= 0) {
    return { rate: commissionRate, commissionAmount: 0, status: "not_required" };
  }

  const commissionRef = db.ref(`platform_commissions/${rideId}`);
  const existingSnap = await commissionRef.get();
  const existing = existingSnap.val() as Record<string, unknown> | null;
  if (
    existing?.status === "paid" ||
    existing?.status === "debt" ||
    existing?.status === "due" ||
    existing?.status === "not_required"
  ) {
    return {
      rate: Number(existing.rate ?? commissionRate),
      commissionAmount: Number(existing.amount ?? commissionAmount),
      status: String(existing.status),
    };
  }

  const maxDebt = await getMaxDriverCommissionDebt();
  let nextBalance = 0;
  const driverBalanceRef = db.ref(`allDrivers/${driverId}/walletBalance`);
  const balanceResult = await driverBalanceRef.transaction((current) => {
    const balance = Number(current ?? 0);
    if (!Number.isFinite(balance)) {
      return;
    }
    const proposedBalance = Number((balance - commissionAmount).toFixed(2));
    if (proposedBalance < -maxDebt) {
      return;
    }
    nextBalance = proposedBalance;
    return proposedBalance;
  });

  const status = balanceResult.committed
    ? nextBalance < 0
      ? "debt"
      : "paid"
    : "due";
  const driverTxRef = db.ref(`walletTransactions/drivers/${driverId}`).push();
  const commissionRecord = {
    id: rideId,
    rideId,
    driverId,
    fareAmount,
    rate: commissionRate,
    amount: commissionAmount,
    status,
    balanceAfter: balanceResult.committed ? nextBalance : undefined,
    maxDebt,
    createdAt: paidAt,
  };

  const writes: Record<string, unknown> = {
    [`platform_commissions/${rideId}`]: commissionRecord,
    [`rideRequests/${rideId}/platformCommissionRate`]: commissionRate,
    [`rideRequests/${rideId}/platformCommissionAmount`]: commissionAmount,
    [`rideRequests/${rideId}/platformCommissionStatus`]: status,
    [`walletTransactions/drivers/${driverId}/${driverTxRef.key}`]: {
      id: driverTxRef.key,
      driverId,
      rideId,
      type: "platform_commission",
      method: "driver_wallet",
      amount: commissionAmount,
      direction: "debit",
      status,
      balanceAfter: balanceResult.committed ? nextBalance : undefined,
      createdAt: paidAt,
    },
    [`invoices/${rideId}`]: {
      id: rideId,
      rideId,
      driverId,
      fareAmount,
      platformCommissionRate: commissionRate,
      platformCommissionAmount: commissionAmount,
      platformCommissionStatus: status,
      paymentMethod: "manual",
      status: "issued",
      issuedAt: paidAt,
    },
  };

  if (status === "paid") {
    writes["admin_finance/platformCommissionBalance"] = ServerValue.increment(commissionAmount);
  } else {
    writes["admin_finance/platformCommissionDue"] = ServerValue.increment(commissionAmount);
  }

  await db.ref().update(writes);
  return { rate: commissionRate, commissionAmount, status };
}

export const checkAccountRole = onCall(async (request) => {
  const email = asString(request.data?.email, "email").toLowerCase();
  const targetRole = asString(request.data?.targetRole, "targetRole");
  if (!["driver", "rider"].includes(targetRole)) {
    throw new HttpsError("invalid-argument", "targetRole must be driver or rider.");
  }

  try {
    const user = await auth.getUserByEmail(email);
    const [driverSnap, riderSnap] = await Promise.all([
      db.ref(`allDrivers/${user.uid}`).get(),
      db.ref(`allUsers/${user.uid}`).get(),
    ]);
    const isDriver = driverSnap.exists();
    const isRider = riderSnap.exists();

    return {
      eligible: targetRole === "driver" ? isDriver && !isRider : isRider && !isDriver,
    };
  } catch (error: unknown) {
    const code = typeof error === "object" && error !== null && "code" in error
      ? String((error as { code?: unknown }).code)
      : "";
    if (code === "auth/user-not-found") {
      return { eligible: false };
    }
    throw error;
  }
});

export const sendRideNotification = onCall(
  { enforceAppCheck: true, consumeAppCheckToken: true },
  async (request) => {
    const uid = requireAuth(request);
    const rideId = asString(request.data?.rideId, "rideId");
    const driverId = asOptionalString(request.data?.driverId);
    const fallbackToken = asOptionalString(request.data?.driverToken);

    const rideSnap = await db.ref(`rideRequests/${rideId}`).get();
    const ride = rideSnap.val() as Record<string, unknown> | null;
    if (!ride || ride.userID !== uid) {
      throw new HttpsError("permission-denied", "Only the ride owner can notify a driver.");
    }

    const resolvedDriverId = driverId ?? asOptionalString(ride.driverID);
    const driverTokenSnap = resolvedDriverId
      ? await db.ref(`allDrivers/${resolvedDriverId}/fcmToken`).get()
      : null;
    const token = asOptionalString(driverTokenSnap?.val()) ?? fallbackToken;
    if (!token) {
      throw new HttpsError("failed-precondition", "Driver FCM token is missing.");
    }

    const pickup = asOptionalString(request.data?.pickup) ?? String(ride.pickUpAddress ?? "");
    const destination =
      asOptionalString(request.data?.destination) ?? String(ride.dropOffAddress ?? "");
    const riderName = asOptionalString(request.data?.riderName) ?? String(ride.userName ?? "Rider");

    await getMessaging().send({
      token,
      notification: {
        title: `Ride request from ${riderName}`,
        body: `${pickup} -> ${destination}`,
      },
      data: {
        rideID: rideId,
        rideId,
        type: "ride_request",
      },
      android: {
        priority: "high",
      },
    });

    return { ok: true };
  },
);

export const dispatchNearestDriver = onCall(
  { enforceAppCheck: true, consumeAppCheckToken: true },
  async (request) => {
    const uid = requireAuth(request);
    const rideId = asString(request.data?.rideId, "rideId");
    const requestedDriverId = asOptionalString(request.data?.driverId);

    const rideSnap = await db.ref(`rideRequests/${rideId}`).get();
    const ride = rideSnap.val() as Record<string, unknown> | null;
    if (!ride || ride.userID !== uid) {
      throw new HttpsError("permission-denied", "Only the ride owner can dispatch drivers.");
    }

    if (requestedDriverId) {
      const [liveSnap, statusSnap] = await Promise.all([
        db.ref(`liveDrivers/${requestedDriverId}`).get(),
        db.ref(`allDrivers/${requestedDriverId}/status`).get(),
      ]);
      if (!liveSnap.exists() || statusSnap.val() !== "approved") {
        throw new HttpsError("failed-precondition", "Selected driver is not available.");
      }
      await db.ref(`allDrivers/${requestedDriverId}/newRideStatus`).set(rideId);
      await db.ref(`rideRequests/${rideId}/dispatch`).set({
        driverId: requestedDriverId,
        status: "sent",
        createdAt: ServerValue.TIMESTAMP,
      });
      return { ok: true, driverId: requestedDriverId };
    }

    const driversSnap = await db.ref("liveDrivers").limitToFirst(50).get();
    const liveDrivers = driversSnap.val() as Record<string, unknown> | null;
    if (!liveDrivers) {
      throw new HttpsError("not-found", "No online drivers are available.");
    }

    let candidateDriverId = "";
    for (const driverId of Object.keys(liveDrivers)) {
      const statusSnap = await db.ref(`allDrivers/${driverId}/status`).get();
      if (statusSnap.val() === "approved") {
        candidateDriverId = driverId;
        break;
      }
      await db.ref(`liveDrivers/${driverId}`).remove();
    }

    if (!candidateDriverId) {
      throw new HttpsError("not-found", "No approved online drivers are available.");
    }

    await db.ref(`allDrivers/${candidateDriverId}/newRideStatus`).set(rideId);
    await db.ref(`rideRequests/${rideId}/dispatch`).set({
      driverId: candidateDriverId,
      status: "sent",
      createdAt: ServerValue.TIMESTAMP,
    });

    return { ok: true, driverId: candidateDriverId };
  },
);

export const acceptRideTransaction = onCall(
  { enforceAppCheck: true, consumeAppCheckToken: true },
  async (request) => {
    const driverUid = requireAuth(request);
    const rideId = asString(request.data?.rideId, "rideId");
    const driverSnap = await db.ref(`allDrivers/${driverUid}`).get();
    const driver = driverSnap.val() as Record<string, unknown> | null;
    if (!driver) {
      throw new HttpsError("permission-denied", "Driver profile is required.");
    }
    if (driver.status !== "approved") {
      throw new HttpsError("permission-denied", "Driver account is not approved.");
    }

    const offeredRideSnap = await db.ref(`allDrivers/${driverUid}/newRideStatus`).get();
    if (offeredRideSnap.val() !== rideId) {
      throw new HttpsError("failed-precondition", "This ride is not currently offered to this driver.");
    }

    const rideRef = db.ref(`rideRequests/${rideId}`);
    const result = await rideRef.transaction((current) => {
      if (!current) {
        return;
      }
      const ride = current as Record<string, unknown>;
      const currentDriver = asOptionalString(ride.driverID);
      const currentStatus = asOptionalString(ride.status) as RideStatus | undefined;
      const canAccept =
        (!currentDriver || currentDriver === "waiting" || currentDriver === driverUid) &&
        (currentStatus === "new" || currentStatus === "waiting");
      if (!canAccept) {
        return;
      }
      return {
        ...ride,
        driverID: driverUid,
        driverName: driver.name ?? "",
        driverPhone: driver.phone ?? "",
        carDetails: `${driver.carColor ?? ""} ${driver.carModel ?? ""} ${driver.carNumber ?? ""}`.trim(),
        carType: driver.carType ?? "",
        status: "accepted",
        acceptedAt: ServerValue.TIMESTAMP,
      };
    });

    if (!result.committed) {
      throw new HttpsError("aborted", "Ride was already accepted or is no longer available.");
    }

    await db.ref(`allDrivers/${driverUid}/newRideStatus`).set("accepted");
    await db.ref(`liveDrivers/${driverUid}`).remove();
    return { ok: true };
  },
);

export const calculateFare = onCall(
  { enforceAppCheck: true, consumeAppCheckToken: true },
  async (request) => {
    requireAuth(request);
    const amount = calculateFareAmount({
      distanceMeters: asNumber(request.data?.distanceMeters, "distanceMeters"),
      durationSeconds: asNumber(request.data?.durationSeconds, "durationSeconds"),
      carType: asString(request.data?.carType, "carType"),
    });
    return { amount, currency: "USD" };
  },
);

export const completeRide = onCall(
  { enforceAppCheck: true, consumeAppCheckToken: true },
  async (request) => {
    const driverUid = requireAuth(request);
    const rideId = asString(request.data?.rideId, "rideId");
    const distanceMeters = asOptionalNumber(request.data?.distanceMeters);
    const durationSeconds = asOptionalNumber(request.data?.durationSeconds);
    const inputCarType = asOptionalString(request.data?.carType);
    let fareAmount = 0;

    const rideRef = db.ref(`rideRequests/${rideId}`);
    const result = await rideRef.transaction((current) => {
      if (!current) {
        return;
      }
      const ride = current as Record<string, unknown>;
      if (ride.driverID !== driverUid || ride.status === "ended") {
        return;
      }
      const rideCarType = inputCarType ?? asOptionalString(ride.carType) ?? "CarX";
      fareAmount =
        distanceMeters !== undefined && durationSeconds !== undefined
          ? calculateFareAmount({ distanceMeters, durationSeconds, carType: rideCarType })
          : moneyValue(ride.serverCalculatedFare ?? ride.fareAmount, "fareAmount");
      return {
        ...ride,
        status: "ended",
        fareAmount,
        serverCalculatedFare: fareAmount,
        completedAt: ServerValue.TIMESTAMP,
      };
    });

    if (!result.committed) {
      throw new HttpsError("aborted", "Ride cannot be completed by this driver.");
    }

    const commission = await settleDriverCommission(rideId, driverUid, fareAmount);
    await db.ref(`allDrivers/${driverUid}/earnings`).set(ServerValue.increment(fareAmount));

    return { ok: true, fareAmount, commission };
  },
);

export const updateDriverEarnings = onCall(
  { enforceAppCheck: true, consumeAppCheckToken: true },
  async (request) => {
    const uid = requireAuth(request);
    await requireAdmin(uid, ["finance", "operations"], request.auth?.token);
    const driverId = asString(request.data?.driverId, "driverId");
    const amount = asNumber(request.data?.amount, "amount");

    await db.ref(`allDrivers/${driverId}/earnings`).set(amount);
    await auditLog(uid, "update_driver_earnings", `allDrivers/${driverId}/earnings`, { amount });
    return { ok: true };
  },
);

export const submitDriverProfileUpdate = onCall(
  { enforceAppCheck: true, consumeAppCheckToken: true },
  async (request) => {
    const driverUid = requireAuth(request);
    const driverSnap = await db.ref(`allDrivers/${driverUid}`).get();
    if (!driverSnap.exists()) {
      throw new HttpsError("permission-denied", "Driver profile is required.");
    }

    const updates = {
      name: asString(request.data?.name, "name"),
      carModel: asString(request.data?.carModel, "carModel"),
      carNumber: asString(request.data?.carNumber, "carNumber"),
      carColor: asString(request.data?.carColor, "carColor"),
      ...(asOptionalString(request.data?.profilePhotoUrl)
        ? { profilePhotoUrl: asOptionalString(request.data?.profilePhotoUrl) }
        : {}),
      ...(asOptionalString(request.data?.profilePhotoStoragePath)
        ? { profilePhotoStoragePath: asOptionalString(request.data?.profilePhotoStoragePath) }
        : {}),
    };
    const documentUpdatesInput = asOptionalRecord(request.data?.documentUpdates) ?? {};
    const documentUpdates: Record<string, unknown> = {};

    for (const [documentType, rawValue] of Object.entries(documentUpdatesInput)) {
      if (!driverDocumentTypes.has(documentType)) {
        throw new HttpsError("invalid-argument", "Invalid document update type.");
      }
      const value = asOptionalRecord(rawValue);
      if (!value) {
        throw new HttpsError("invalid-argument", "Document update must be an object.");
      }
      documentUpdates[documentType] = {
        type: documentType,
        status: "pending",
        storagePath: asString(value.storagePath, "storagePath"),
        downloadUrl: asString(value.downloadUrl, "downloadUrl"),
        uploadedAt: ServerValue.TIMESTAMP,
      };
    }

    const hasDocumentUpdates = Object.keys(documentUpdates).length > 0;
    await db.ref(`pendingDataUpdates/drivers/${driverUid}`).set({
      driverId: driverUid,
      updates,
      documentUpdates,
      status: hasDocumentUpdates ? "pending" : "applied",
      createdAt: ServerValue.TIMESTAMP,
    });
    await db.ref(`allDrivers/${driverUid}`).update({
      ...updates,
      isProfileUnderReview: hasDocumentUpdates,
      profileUpdatedAt: ServerValue.TIMESTAMP,
    });

    return { ok: true };
  },
);

export const approveDriverProfileUpdate = onCall(
  { enforceAppCheck: true, consumeAppCheckToken: true },
  async (request) => {
    const adminUid = requireAuth(request);
    await requireAdmin(adminUid, ["operations"], request.auth?.token);
    const driverId = asString(request.data?.driverId, "driverId");

    const pendingRef = db.ref(`pendingDataUpdates/drivers/${driverId}`);
    const pendingSnap = await pendingRef.get();
    const pending = pendingSnap.val() as {
      updates?: Record<string, unknown>;
      documentUpdates?: Record<string, unknown>;
    } | null;
    if (!pending?.updates) {
      throw new HttpsError("not-found", "No pending profile update was found.");
    }

    await db.ref(`allDrivers/${driverId}`).update({
      ...pending.updates,
      isProfileUnderReview: false,
      profileReviewedAt: ServerValue.TIMESTAMP,
    });
    if (pending.documentUpdates) {
      const documentWrites: Record<string, unknown> = {};
      for (const [documentType, documentValue] of Object.entries(pending.documentUpdates)) {
        if (!driverDocumentTypes.has(documentType)) {
          continue;
        }
        documentWrites[`driver_documents/${driverId}/${documentType}`] = {
          ...(documentValue as Record<string, unknown>),
          status: "approved",
          reviewedBy: adminUid,
          reviewedAt: ServerValue.TIMESTAMP,
        };
      }
      if (Object.keys(documentWrites).length > 0) {
        await db.ref().update(documentWrites);
      }
    }
    await pendingRef.update({
      status: "approved",
      reviewedBy: adminUid,
      reviewedAt: ServerValue.TIMESTAMP,
    });
    await auditLog(adminUid, "approve_driver_profile_update", `allDrivers/${driverId}`);

    return { ok: true };
  },
);

export const rejectDriverProfileUpdate = onCall(
  { enforceAppCheck: true, consumeAppCheckToken: true },
  async (request) => {
    const adminUid = requireAuth(request);
    await requireAdmin(adminUid, ["operations"], request.auth?.token);
    const driverId = asString(request.data?.driverId, "driverId");
    const reason = asOptionalString(request.data?.reason) ?? "Rejected by operations admin";

    await db.ref(`pendingDataUpdates/drivers/${driverId}`).update({
      status: "rejected",
      reviewNotes: reason,
      reviewedBy: adminUid,
      reviewedAt: ServerValue.TIMESTAMP,
    });
    await db.ref(`allDrivers/${driverId}`).update({
      isProfileUnderReview: false,
    });
    await auditLog(adminUid, "reject_driver_profile_update", `allDrivers/${driverId}`, {
      reason,
    });

    return { ok: true };
  },
);

export const createDriverDeposit = onCall(
  async (request) => {
    const driverUid = requireAuth(request);
    const amount = asPositiveAmount(request.data?.amount, "amount");
    const method = asString(request.data?.method, "method");

    const txRef = db.ref(`walletTransactions/drivers/${driverUid}`).push();
    await txRef.set({
      id: txRef.key,
      driverId: driverUid,
      type: "deposit",
      method,
      amount,
      direction: "credit",
      status: "posted",
      createdAt: ServerValue.TIMESTAMP,
    });
    await db.ref(`allDrivers/${driverUid}/walletBalance`).set(ServerValue.increment(amount));

    return { ok: true, transactionId: txRef.key };
  },
);

export const createRiderDeposit = onCall(
  async (request) => {
    const riderUid = requireAuth(request);
    const amount = asPositiveAmount(request.data?.amount, "amount");
    const method = asString(request.data?.method, "method");

    const riderSnap = await db.ref(`allUsers/${riderUid}`).get();
    if (!riderSnap.exists()) {
      throw new HttpsError("permission-denied", "Rider profile is required.");
    }

    const depositRef = db.ref(`wallet_deposits/${riderUid}`).push();
    await depositRef.set({
      id: depositRef.key,
      userId: riderUid,
      type: "deposit",
      method,
      amount,
      direction: "credit",
      status: "posted",
      createdAt: ServerValue.TIMESTAMP,
    });
    await db.ref(`allUsers/${riderUid}/wallet_balance`).set(ServerValue.increment(amount));

    return { ok: true, depositId: depositRef.key };
  },
);

export const payRideFromRiderWallet = onCall(
  { enforceAppCheck: true, consumeAppCheckToken: true },
  async (request) => {
    const riderUid = requireAuth(request);
    const rideId = asString(request.data?.rideId, "rideId");
    const rideRef = db.ref(`rideRequests/${rideId}`);
    let driverId = "";
    let fareAmount = 0;

    const claimResult = await rideRef.transaction((current) => {
      if (!current) {
        return;
      }
      const ride = current as Record<string, unknown>;
      if (ride.userID !== riderUid || ride.status !== "ended") {
        return;
      }
      if (ride.paymentStatus === "paid") {
        return ride;
      }
      if (ride.paymentStatus === "processing") {
        return;
      }
      driverId = asString(ride.driverID, "driverID");
      fareAmount = moneyValue(ride.serverCalculatedFare ?? ride.fareAmount, "fareAmount");
      return {
        ...ride,
        paymentMethod: "wallet",
        paymentStatus: "processing",
        paymentStartedAt: ServerValue.TIMESTAMP,
      };
    });

    if (!claimResult.committed) {
      throw new HttpsError("aborted", "Ride is not ready for wallet payment.");
    }

    const claimedRide = claimResult.snapshot.val() as Record<string, unknown> | null;
    if (claimedRide?.paymentStatus === "paid") {
      return { ok: true, alreadyPaid: true };
    }
    driverId = driverId || asString(claimedRide?.driverID, "driverID");
    fareAmount = fareAmount || moneyValue(
      claimedRide?.serverCalculatedFare ?? claimedRide?.fareAmount,
      "fareAmount",
    );

    const riderBalanceRef = db.ref(`allUsers/${riderUid}/wallet_balance`);
    const balanceResult = await riderBalanceRef.transaction((current) => {
      const balance = Number(current ?? 0);
      if (!Number.isFinite(balance) || balance < fareAmount) {
        return;
      }
      return Number((balance - fareAmount).toFixed(2));
    });

    if (!balanceResult.committed) {
      await rideRef.update({
        paymentStatus: "unpaid",
        paymentFailureReason: "insufficient_rider_wallet_balance",
      });
      throw new HttpsError("failed-precondition", "Insufficient rider wallet balance.");
    }

    const paymentRef = db.ref(`payment_records/${riderUid}`).push();
    const paidAt = ServerValue.TIMESTAMP;

    await db.ref().update({
      [`rideRequests/${rideId}/paymentStatus`]: "paid",
      [`rideRequests/${rideId}/paymentMethod`]: "wallet",
      [`rideRequests/${rideId}/paidAt`]: paidAt,
      [`payment_records/${riderUid}/${paymentRef.key}`]: {
        id: paymentRef.key,
        userId: riderUid,
        driverId,
        rideId,
        provider: "wallet",
        amount: fareAmount,
        direction: "debit",
        status: "paid",
        createdAt: paidAt,
      },
    });
    const commission = await settleDriverCommission(rideId, driverId, fareAmount, paidAt);

    return { ok: true, amount: fareAmount, commission };
  },
);

export const requestDriverPayout = onCall(
  async (request) => {
    const driverUid = requireAuth(request);
    const amount = asPositiveAmount(request.data?.amount, "amount");
    const method = asString(request.data?.method, "method");

    const balanceSnap = await db.ref(`allDrivers/${driverUid}/walletBalance`).get();
    const balance = Number(balanceSnap.val() ?? 0);
    if (!Number.isFinite(balance) || amount > balance) {
      throw new HttpsError("failed-precondition", "Requested amount exceeds wallet balance.");
    }

    const payoutRef = db.ref("payoutRequests").push();
    await payoutRef.set({
      id: payoutRef.key,
      driverId: driverUid,
      amount,
      method,
      status: "pending",
      createdAt: ServerValue.TIMESTAMP,
    });

    return { ok: true, requestId: payoutRef.key };
  },
);

export const approveDriverPayout = onCall(
  { enforceAppCheck: true, consumeAppCheckToken: true },
  async (request) => {
    const adminUid = requireAuth(request);
    await requireAdmin(adminUid, ["finance"], request.auth?.token);
    const requestId = asString(request.data?.requestId, "requestId");

    const payoutRef = db.ref(`payoutRequests/${requestId}`);
    const payoutSnap = await payoutRef.get();
    const payout = payoutSnap.val() as Record<string, unknown> | null;
    if (!payout || payout.status !== "pending") {
      throw new HttpsError("failed-precondition", "Payout request is not pending.");
    }

    const driverId = asString(payout.driverId, "driverId");
    const amount = asPositiveAmount(payout.amount, "amount");
    const balanceRef = db.ref(`allDrivers/${driverId}/walletBalance`);
    const result = await balanceRef.transaction((current) => {
      const balance = Number(current ?? 0);
      if (!Number.isFinite(balance) || balance < amount) {
        return;
      }
      return Number((balance - amount).toFixed(2));
    });

    if (!result.committed) {
      throw new HttpsError("failed-precondition", "Insufficient wallet balance.");
    }

    await payoutRef.update({
      status: "approved",
      reviewedBy: adminUid,
      reviewedAt: ServerValue.TIMESTAMP,
    });
    await db.ref(`walletTransactions/drivers/${driverId}`).push({
      driverId,
      type: "payout",
      requestId,
      amount,
      direction: "debit",
      status: "posted",
      createdAt: ServerValue.TIMESTAMP,
    });
    await auditLog(adminUid, "approve_driver_payout", `payoutRequests/${requestId}`, {
      driverId,
      amount,
    });

    return { ok: true };
  },
);

export const approveWithdrawal = onCall(
  { enforceAppCheck: true, consumeAppCheckToken: true },
  async (request) => {
    const uid = requireAuth(request);
    await requireAdmin(uid, ["finance"], request.auth?.token);
    const driverId = asString(request.data?.driverId, "driverId");
    const requestId = asString(request.data?.requestId, "requestId");

    await db.ref(`withdraw_requests/${driverId}/${requestId}`).update({
      status: "approved",
      reviewedBy: uid,
      reviewedAt: ServerValue.TIMESTAMP,
    });
    await auditLog(uid, "approve_withdrawal", `withdraw_requests/${driverId}/${requestId}`);
    return { ok: true };
  },
);

export const rejectWithdrawal = onCall(
  { enforceAppCheck: true, consumeAppCheckToken: true },
  async (request) => {
    const uid = requireAuth(request);
    await requireAdmin(uid, ["finance"], request.auth?.token);
    const driverId = asString(request.data?.driverId, "driverId");
    const requestId = asString(request.data?.requestId, "requestId");
    const reason = asOptionalString(request.data?.reason) ?? "Rejected by finance admin";

    await db.ref(`withdraw_requests/${driverId}/${requestId}`).update({
      status: "rejected",
      reviewNotes: reason,
      reviewedBy: uid,
      reviewedAt: ServerValue.TIMESTAMP,
    });
    await auditLog(uid, "reject_withdrawal", `withdraw_requests/${driverId}/${requestId}`, {
      reason,
    });
    return { ok: true };
  },
);

export const adminAuditLogger = onCall(
  { enforceAppCheck: true, consumeAppCheckToken: true },
  async (request) => {
    const uid = requireAuth(request);
    await requireAdmin(uid, ["owner", "operations", "finance", "support"], request.auth?.token);
    const action = asString(request.data?.action, "action");
    const targetPath = asString(request.data?.targetPath, "targetPath");
    const details =
      typeof request.data?.details === "object" && request.data?.details !== null
        ? (request.data.details as Record<string, unknown>)
        : {};

    await auditLog(uid, action, targetPath, details);
    return { ok: true };
  },
);

export const verifyDriverDocuments = onCall(
  { enforceAppCheck: true, consumeAppCheckToken: true },
  async (request) => {
    const uid = requireAuth(request);
    await requireAdmin(uid, ["operations"], request.auth?.token);
    const driverId = asString(request.data?.driverId, "driverId");
    const status = asString(request.data?.status, "status");
    if (!["pending", "approved", "rejected"].includes(status)) {
      throw new HttpsError("invalid-argument", "Invalid document status.");
    }
    const notes = asOptionalString(request.data?.notes) ?? "";

    await db.ref(`driver_documents/${driverId}/review`).update({
      status,
      notes,
      reviewedBy: uid,
      reviewedAt: ServerValue.TIMESTAMP,
    });
    await db.ref(`allDrivers/${driverId}`).update({
      verificationStatus: status,
      status: status === "approved" ? "approved" : status,
      reviewNotes: notes,
    });
    await auditLog(uid, "verify_driver_documents", `driver_documents/${driverId}`, {
      status,
      notes,
    });
    return { ok: true };
  },
);

export const setAdminRole = onCall(
  { enforceAppCheck: true, consumeAppCheckToken: true },
  async (request) => {
    const ownerUid = requireAuth(request);
    await requireAdmin(ownerUid, ["owner"], request.auth?.token);

    const targetUid = asString(request.data?.uid, "uid");
    const email = asString(request.data?.email, "email").toLowerCase();
    const role = asString(request.data?.role, "role");
    if (!isAdminRole(role)) {
      throw new HttpsError("invalid-argument", "Invalid admin role.");
    }
    const enabled = request.data?.enabled !== false;

    await db.ref(`admins/${targetUid}`).set({
      enabled,
      role,
      email,
      updatedBy: ownerUid,
      updatedAt: ServerValue.TIMESTAMP,
    });
    await writeAdminClaims(targetUid, enabled, role);
    await auditLog(ownerUid, "set_admin_role", `admins/${targetUid}`, { role, enabled, email });

    return { ok: true };
  },
);

export const syncOwnAdminClaims = onCall(
  async (request) => {
    const uid = requireSignedIn(request);
    const snap = await db.ref(`admins/${uid}`).get();
    const value = snap.val() as { enabled?: boolean; role?: AdminRole; email?: string } | null;
    if (!value?.enabled || !isAdminRole(value.role)) {
      await writeAdminClaims(uid, false, "support");
      throw new HttpsError("permission-denied", "Admin access is not enabled.");
    }

    await writeAdminClaims(uid, true, value.role);
    await auditLog(uid, "sync_own_admin_claims", `admins/${uid}`, {
      role: value.role,
      email: value.email ?? "",
    });

    return { ok: true, role: value.role };
  },
);
