/**
 * Import function triggers from their respective submodules:
 *
 * import {onCall} from "firebase-functions/v2/https";
 * import {onDocumentWritten} from "firebase-functions/v2/firestore";
 *
 * See a full list of supported triggers at https://firebase.google.com/docs/functions
 */

import {setGlobalOptions} from "firebase-functions";
import {onDocumentCreated, onDocumentUpdated} from "firebase-functions/v2/firestore";
import * as logger from "firebase-functions/logger";
import * as admin from "firebase-admin";

// Start writing functions
// https://firebase.google.com/docs/functions/typescript

// For cost control, you can set the maximum number of containers that can be
// running at the same time. This helps mitigate the impact of unexpected
// traffic spikes by instead downgrading performance. This limit is a
// per-function limit. You can override the limit for each function using the
// `maxInstances` option in the function's options, e.g.
// `onRequest({maxInstances: 5}, (req, res) => { ... })`.
// NOTE: setGlobalOptions does not apply to functions using the v1 API. V1
// functions should each use functions.runWith({maxInstances: 10}) instead.
// In the v1 API, each function can only serve one request per container, so
// this will be the maximum concurrent request count.
setGlobalOptions({ maxInstances: 10 });

if (admin.apps.length === 0) {
  admin.initializeApp();
}

const firestore = admin.firestore();
const realtimeDb = admin.database();
const messaging = admin.messaging();

const ASSIGNMENT_TIMEOUT_MS = 3 * 60 * 1000;

type Coordinates = {
  latitude: number;
  longitude: number;
};

type DriverCandidate = {
  id: string;
  location: Coordinates;
  distanceKm: number;
};

type TripPricingSnapshot = {
  baseCents: number;
  perKmCents: number;
  perMinCents: number;
  perWaitMinCents: number;
  multipliers: Record<string, number>;
  estimatedTotalCents?: number;
};

type TripMeteringSnapshot = {
  totalMinutes: number;
  totalWaitMinutes: number;
  totalDistanceKm: number;
  estimatedCostCents: number;
  activeMultiplierId?: string;
};

type TripChargeBreakdown = {
  baseCents: number;
  distanceCents: number;
  timeCents: number;
  waitCents: number;
  subtotalCents: number;
  multiplierId?: string;
  multiplierValue: number;
  totalCents: number;
  totalDistanceKm: number;
  totalMinutes: number;
  totalWaitMinutes: number;
  calculatedFrom: "metering" | "estimate";
};

export const assignDriverOnTripCreation = onDocumentCreated(
  {
    document: "trips/{tripId}",
    region: "europe-southwest1",
  },
  async (event) => {
    const snapshot = event.data;
    if (!snapshot) {
      logger.warn("Trip creation event missing snapshot.");
      return;
    }

    const tripId = event.params.tripId;
    const tripData = snapshot.data();
    const status = tripData?.status?.toString()?.toUpperCase();
    const clientId = tripData?.clientId?.toString();

    if (status !== "REQUESTED") {
      logger.info("Trip status is not REQUESTED, skipping.", {
        tripId,
        status,
      });
      return;
    }

    const pickupLocation = parseCoordinates(tripData?.pickup);
    if (!pickupLocation) {
      logger.error("Trip pickup location missing or invalid.", { tripId });
      await markTripUnfulfilled(tripId, clientId, "pickup_missing");
      return;
    }

    logger.info("Finding available drivers for trip.", { tripId });
    const availableDrivers = await fetchAvailableDrivers();
    if (availableDrivers.length === 0) {
      logger.warn("No available drivers found.", { tripId });
      await markTripUnfulfilled(tripId, clientId, "no_drivers");
      return;
    }

    const candidates = await resolveDriverCandidates(
      availableDrivers,
      pickupLocation,
    );
    if (candidates.length === 0) {
      logger.warn("No driver locations available.", { tripId });
      await markTripUnfulfilled(tripId, clientId, "no_locations");
      return;
    }

    const nearestDriver = candidates[0];
    logger.info("Assigning nearest driver.", {
      tripId,
      driverId: nearestDriver.id,
      distanceKm: nearestDriver.distanceKm,
    });

    const tripRef = firestore.doc(`trips/${tripId}`);
    await tripRef.update({
      assignedDriverId: nearestDriver.id,
      status: "DRIVER_ASSIGNED",
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      driverAssignedAt: admin.firestore.FieldValue.serverTimestamp(),
    });

    await notifyDriver(nearestDriver.id, {
      title: "New trip request",
      body: "New trip request",
      data: { tripId },
    });

    await waitForDriverAcceptance(tripId, clientId);
  },
);

export const finalizeTripOnCompletion = onDocumentUpdated(
  {
    document: "trips/{tripId}",
    region: "europe-southwest1",
  },
  async (event) => {
    const beforeData = event.data?.before.data();
    const afterData = event.data?.after.data();
    if (!afterData) {
      logger.warn("Trip update event missing data.");
      return;
    }

    const beforeStatus = normalizeTripStatus(beforeData?.status);
    const afterStatus = normalizeTripStatus(afterData?.status);
    if (afterStatus !== "COMPLETED" || beforeStatus === "COMPLETED") {
      return;
    }

    const tripId = event.params.tripId;
    const clientId = afterData?.clientId?.toString();
    if (!clientId) {
      logger.error("Completed trip missing clientId.", {tripId});
      return;
    }

    logger.info("Finalizing completed trip.", {tripId, clientId});
    const tripRef = firestore.doc(`trips/${tripId}`);
    const balanceRef = firestore.doc(`balances/${clientId}`);

    await firestore.runTransaction(async (transaction) => {
      const tripSnapshot = await transaction.get(tripRef);
      const tripData = tripSnapshot.data();
      if (!tripData) {
        logger.warn("Trip missing during finalize transaction.", {tripId});
        return;
      }

      const currentStatus = normalizeTripStatus(tripData.status);
      if (currentStatus !== "COMPLETED") {
        logger.info("Trip no longer completed, skipping charge.", {
          tripId,
          currentStatus,
        });
        return;
      }

      if (hasChargeApplied(tripData)) {
        logger.info("Trip already charged, skipping.", {tripId});
        return;
      }

      const pricingSnapshot = parsePricingSnapshot(tripData.pricingSnapshot);
      const meteringSnapshot = parseMeteringSnapshot(tripData.meteringSnapshot);
      const chargeBreakdown = buildChargeBreakdown(
        pricingSnapshot,
        meteringSnapshot,
      );

      const balanceSnapshot = await transaction.get(balanceRef);
      const balanceData = balanceSnapshot.data() ?? {};
      const balanceCents = parseNumber(balanceData.balanceCents);
      const debtLimitCents = parseNumber(balanceData.debtLimitCents, -2000);
      const updatedBalanceCents = balanceCents - chargeBreakdown.totalCents;

      transaction.set(
        balanceRef,
        {
          balanceCents: updatedBalanceCents,
          debtLimitCents,
          updatedAt: admin.firestore.FieldValue.serverTimestamp(),
        },
        {merge: true},
      );

      transaction.update(tripRef, {
        status: "CHARGED",
        finalCostCents: chargeBreakdown.totalCents,
        receipt: chargeBreakdown,
        chargeAppliedAt: admin.firestore.FieldValue.serverTimestamp(),
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      });

      logger.info("Trip charged and balance updated.", {
        tripId,
        clientId,
        totalCents: chargeBreakdown.totalCents,
        updatedBalanceCents,
      });
    });
  },
);

async function fetchAvailableDrivers(): Promise<string[]> {
  const snapshot = await firestore
    .collection("users")
    .where("role", "==", "driver")
    .where("isActive", "==", true)
    .get();

  const driverIds: string[] = [];
  await Promise.all(
    snapshot.docs.map(async (doc) => {
      const data = doc.data();
      if (data?.availability === false) {
        return;
      }
      const status = await firestore.doc(`drivers/${doc.id}/status`).get();
      const isAvailable = status.data()?.isAvailable;
      if (isAvailable === false) {
        return;
      }
      driverIds.push(doc.id);
    }),
  );

  logger.info("Available drivers fetched.", { count: driverIds.length });
  return driverIds;
}

async function resolveDriverCandidates(
  driverIds: string[],
  pickup: Coordinates,
): Promise<DriverCandidate[]> {
  const candidates: DriverCandidate[] = [];
  await Promise.all(
    driverIds.map(async (driverId) => {
      const location = await fetchDriverLocation(driverId);
      if (!location) {
        return;
      }
      const distanceKm = calculateDistanceKm(pickup, location);
      candidates.push({ id: driverId, location, distanceKm });
    }),
  );

  candidates.sort((a, b) => a.distanceKm - b.distanceKm);
  return candidates;
}

async function fetchDriverLocation(
  driverId: string,
): Promise<Coordinates | null> {
  const realtimeSnapshot = await realtimeDb
    .ref(`driverLocations/${driverId}`)
    .get();
  const realtimeData = realtimeSnapshot.val();
  const realtimeLocation = parseCoordinates(realtimeData);
  if (realtimeLocation) {
    return realtimeLocation;
  }

  const firestoreSnapshot = await firestore
    .doc(`driverLocations/${driverId}`)
    .get();
  const firestoreLocation = parseCoordinates(firestoreSnapshot.data());
  if (firestoreLocation) {
    return firestoreLocation;
  }

  logger.warn("Driver location missing.", { driverId });
  return null;
}

function parseCoordinates(payload: unknown): Coordinates | null {
  if (!payload || typeof payload !== "object") {
    return null;
  }
  const record = payload as Record<string, unknown>;
  const latitude =
    typeof record.latitude === "number"
      ? record.latitude
      : typeof record.lat === "number"
        ? record.lat
        : null;
  const longitude =
    typeof record.longitude === "number"
      ? record.longitude
      : typeof record.lng === "number"
        ? record.lng
        : null;
  if (latitude === null || longitude === null) {
    return null;
  }
  return { latitude, longitude };
}

function calculateDistanceKm(origin: Coordinates, target: Coordinates): number {
  const toRadians = (value: number) => (value * Math.PI) / 180;
  const earthRadiusKm = 6371;
  const dLat = toRadians(target.latitude - origin.latitude);
  const dLng = toRadians(target.longitude - origin.longitude);
  const originLat = toRadians(origin.latitude);
  const targetLat = toRadians(target.latitude);

  const a =
    Math.sin(dLat / 2) * Math.sin(dLat / 2) +
    Math.sin(dLng / 2) *
      Math.sin(dLng / 2) *
      Math.cos(originLat) *
      Math.cos(targetLat);
  const c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
  return earthRadiusKm * c;
}

function normalizeTripStatus(value: unknown): string {
  return value?.toString()?.toUpperCase() ?? "";
}

function hasChargeApplied(tripData: Record<string, unknown>): boolean {
  const status = normalizeTripStatus(tripData.status);
  if (status === "CHARGED" || status === "CHARGE_APPLIED") {
    return true;
  }
  return tripData.chargeAppliedAt != null || tripData.finalCostCents != null;
}

function parsePricingSnapshot(value: unknown): TripPricingSnapshot {
  if (!value || typeof value !== "object") {
    return {
      baseCents: 0,
      perKmCents: 0,
      perMinCents: 0,
      perWaitMinCents: 0,
      multipliers: {},
    };
  }
  const record = value as Record<string, unknown>;
  return {
    baseCents: parseNumber(record.baseCents),
    perKmCents: parseNumber(record.perKmCents),
    perMinCents: parseNumber(record.perMinCents),
    perWaitMinCents: parseNumber(record.perWaitMinCents),
    multipliers: parseMultiplierMap(record.multipliers),
    estimatedTotalCents:
      typeof record.estimatedTotalCents === "number" ?
        record.estimatedTotalCents :
        undefined,
  };
}

function parseMeteringSnapshot(value: unknown): TripMeteringSnapshot | null {
  if (!value || typeof value !== "object") {
    return null;
  }
  const record = value as Record<string, unknown>;
  return {
    totalMinutes: parseNumber(record.totalMinutes),
    totalWaitMinutes: parseNumber(record.totalWaitMinutes),
    totalDistanceKm: parseNumber(record.totalDistanceKm),
    estimatedCostCents: parseNumber(record.estimatedCostCents),
    activeMultiplierId:
      typeof record.activeMultiplierId === "string" ?
        record.activeMultiplierId :
        undefined,
  };
}

function parseMultiplierMap(value: unknown): Record<string, number> {
  if (!value || typeof value !== "object") {
    return {};
  }
  return Object.entries(value as Record<string, unknown>).reduce(
    (acc, [key, rawValue]) => {
      if (typeof rawValue === "number" && !Number.isNaN(rawValue)) {
        acc[key] = rawValue;
      }
      return acc;
    },
    {} as Record<string, number>,
  );
}

function parseNumber(value: unknown, fallback = 0): number {
  return typeof value === "number" && !Number.isNaN(value) ? value : fallback;
}

function buildChargeBreakdown(
  pricing: TripPricingSnapshot,
  metering: TripMeteringSnapshot | null,
): TripChargeBreakdown {
  if (!metering) {
    const totalCents = pricing.estimatedTotalCents ?? 0;
    logger.warn("Metering snapshot missing, using estimate.", {totalCents});
    return {
      baseCents: pricing.baseCents,
      distanceCents: 0,
      timeCents: 0,
      waitCents: 0,
      subtotalCents: totalCents,
      multiplierId: undefined,
      multiplierValue: 1,
      totalCents,
      totalDistanceKm: 0,
      totalMinutes: 0,
      totalWaitMinutes: 0,
      calculatedFrom: "estimate",
    };
  }

  const distanceCents = Math.round(pricing.perKmCents * metering.totalDistanceKm);
  const timeCents = pricing.perMinCents * metering.totalMinutes;
  const waitCents = pricing.perWaitMinCents * metering.totalWaitMinutes;
  const subtotalCents =
    pricing.baseCents + distanceCents + timeCents + waitCents;

  const multiplierValue =
    metering.activeMultiplierId ?
      pricing.multipliers[metering.activeMultiplierId] ?? 1 :
      1;
  const totalCents = Math.round(subtotalCents * multiplierValue);

  return {
    baseCents: pricing.baseCents,
    distanceCents,
    timeCents,
    waitCents,
    subtotalCents,
    multiplierId: metering.activeMultiplierId,
    multiplierValue,
    totalCents,
    totalDistanceKm: metering.totalDistanceKm,
    totalMinutes: metering.totalMinutes,
    totalWaitMinutes: metering.totalWaitMinutes,
    calculatedFrom: "metering",
  };
}

async function notifyDriver(
  driverId: string,
  message: {
    title: string;
    body: string;
    data?: Record<string, string>;
  },
): Promise<void> {
  const tokens = await fetchUserTokens(driverId);
  if (tokens.length === 0) {
    logger.warn("No notification tokens for driver.", { driverId });
    return;
  }

  await messaging.sendEachForMulticast({
    tokens,
    notification: {
      title: message.title,
      body: message.body,
    },
    data: message.data,
  });

  logger.info("Driver notification sent.", { driverId, tokens: tokens.length });
}

async function notifyClientUnfulfilled(
  clientId: string,
  tripId: string,
): Promise<void> {
  const tokens = await fetchUserTokens(clientId);
  if (tokens.length === 0) {
    logger.warn("No notification tokens for client.", { clientId, tripId });
    return;
  }

  await messaging.sendEachForMulticast({
    tokens,
    notification: {
      title: "Pedido de viagem não atribuído",
      body: "Não foi possível encontrar um motorista disponível.",
    },
    data: { tripId },
  });

  logger.info("Client unfulfilled notification sent.", { clientId, tripId });
}

async function fetchUserTokens(userId: string): Promise<string[]> {
  const snapshot = await firestore.doc(`users/${userId}`).get();
  const data = snapshot.data();
  if (!data) {
    return [];
  }

  const tokens: string[] = [];
  const singleToken = data.fcmToken;
  const multiTokens = data.fcmTokens ?? data.notificationTokens;
  if (typeof singleToken === "string" && singleToken.length > 0) {
    tokens.push(singleToken);
  }
  if (Array.isArray(multiTokens)) {
    multiTokens.forEach((token) => {
      if (typeof token === "string" && token.length > 0) {
        tokens.push(token);
      }
    });
  }
  return tokens;
}

async function waitForDriverAcceptance(
  tripId: string,
  clientId?: string,
): Promise<void> {
  logger.info("Starting assignment timeout timer.", { tripId });
  await new Promise((resolve) => setTimeout(resolve, ASSIGNMENT_TIMEOUT_MS));

  const tripSnapshot = await firestore.doc(`trips/${tripId}`).get();
  const tripData = tripSnapshot.data();
  const status = tripData?.status?.toString()?.toUpperCase();
  if (status !== "DRIVER_ASSIGNED") {
    logger.info("Trip no longer waiting for driver.", { tripId, status });
    return;
  }

  await firestore.doc(`trips/${tripId}`).update({
    status: "UNFULFILLED",
    updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    unfulfilledAt: admin.firestore.FieldValue.serverTimestamp(),
  });

  logger.warn("Trip marked as unfulfilled.", { tripId });
  if (clientId) {
    await notifyClientUnfulfilled(clientId, tripId);
  }
}

async function markTripUnfulfilled(
  tripId: string,
  clientId: string | undefined,
  reason: string,
): Promise<void> {
  await firestore.doc(`trips/${tripId}`).update({
    status: "UNFULFILLED",
    updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    unfulfilledAt: admin.firestore.FieldValue.serverTimestamp(),
    unfulfilledReason: reason,
  });
  logger.warn("Trip marked as unfulfilled.", { tripId, reason });
  if (clientId) {
    await notifyClientUnfulfilled(clientId, tripId);
  }
}

// export const helloWorld = onRequest((request, response) => {
//   logger.info("Hello logs!", {structuredData: true});
//   response.send("Hello from Firebase!");
// });
