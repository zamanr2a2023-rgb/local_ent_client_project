import { HttpsError } from "firebase-functions/v2/https";

import {
  TRIP_PACKAGE_BOOKING_MODES,
  TRIP_PACKAGE_BOOKING_STATUSES,
  TRIP_PACKAGE_LEG_STATUSES,
  TRIP_PACKAGE_LEG_TYPES,
  TRIP_PACKAGE_REFUND_STATUSES,
  buildTripPackageLegPlans,
  buildTripPackageReservationId,
  buildTripPackageTaskId,
  buildTripPackageTripId,
  deriveTripPackageBookingStatus,
  resolveTripPackageBookingAmount,
  validateTripPackageBookingRules,
} from "./buildTripsFunctions";

function assert(condition: boolean, message: string): void {
  if (!condition) {
    throw new Error(message);
  }
}

function expectHttpsError(fn: () => void, code: string, message: string): void {
  try {
    fn();
    throw new Error("Expected function to throw.");
  } catch (error) {
    assert(error instanceof HttpsError, message);
    const httpsError = error as HttpsError;
    assert(
      httpsError.code === code,
      `Expected code ${code}, got ${httpsError.code}.`,
    );
  }
}

function buildPackageDocument() {
  return {
    id: "package_1",
    name: "Praia",
    description: "Pacote praia",
    photoUrl: "https://example.com/package.jpg",
    destination: {
      latitude: 14.91,
      longitude: -23.52,
      address: "Praia central",
    },
    transportType: {
      id: "standard",
      name: "Standard",
    },
    oneWayPrice: {
      amountMinor: 2500,
      currency: "EUR",
    },
    roundTripPrice: {
      amountMinor: 4200,
      currency: "EUR",
    },
    isActive: true,
    minimumLeadTimeMinutes: 15,
    minimumReturnGapMinutes: 30,
    activationLeadTimeMinutes: 15,
    snapshotVersion: 1,
    checkoutCopy: "Inclui reserva imediata.",
  };
}

function testResolveTripPackageBookingAmount(): void {
  const packageDocument = buildPackageDocument();

  const oneWay = resolveTripPackageBookingAmount({
    packageDocument,
    mode: TRIP_PACKAGE_BOOKING_MODES.oneWay,
  });
  const roundTrip = resolveTripPackageBookingAmount({
    packageDocument,
    mode: TRIP_PACKAGE_BOOKING_MODES.roundTrip,
  });

  assert(oneWay.amountMinor === 2500, "Expected one-way package amount.");
  assert(roundTrip.amountMinor === 4200, "Expected round-trip package amount.");
}

function testBuildTripPackageLegPlans(): void {
  const outboundPickupAt = new Date("2026-06-01T10:00:00.000Z");
  const returnPickupAt = new Date("2026-06-01T12:00:00.000Z");
  const pickup = {
    latitude: 14.92,
    longitude: -23.51,
    address: "Hotel",
  };
  const packageDocument = buildPackageDocument();

  const plans = buildTripPackageLegPlans({
    pickup,
    packageDocument,
    outboundPickupAt,
    returnPickupAt,
    mode: TRIP_PACKAGE_BOOKING_MODES.roundTrip,
  });

  assert(plans.length === 2, "Expected two leg plans for round trip.");
  assert(
    plans[0].legType === TRIP_PACKAGE_LEG_TYPES.outbound,
    "Expected first leg to be outbound.",
  );
  assert(
    plans[0].activationAt.toISOString() === "2026-06-01T09:45:00.000Z",
    "Expected outbound activation lead time.",
  );
  assert(
    plans[1].legType === TRIP_PACKAGE_LEG_TYPES.return,
    "Expected second leg to be return.",
  );
  assert(
    plans[1].pickup.address === packageDocument.destination.address,
    "Expected return pickup to originate at package destination.",
  );
  assert(
    plans[1].dropoff.address === pickup.address,
    "Expected return dropoff to be the original pickup.",
  );
}

function testValidateTripPackageBookingRules(): void {
  const packageDocument = buildPackageDocument();
  const now = new Date("2026-06-01T09:00:00.000Z");

  validateTripPackageBookingRules({
    packageDocument,
    payload: {
      outboundPickupAt: new Date("2026-06-01T10:00:00.000Z"),
      mode: TRIP_PACKAGE_BOOKING_MODES.roundTrip,
      returnPickupAt: new Date("2026-06-01T11:00:00.000Z"),
    },
    now,
  });

  expectHttpsError(
    () =>
      validateTripPackageBookingRules({
        packageDocument,
        payload: {
          outboundPickupAt: new Date("2026-06-01T09:10:00.000Z"),
          mode: TRIP_PACKAGE_BOOKING_MODES.oneWay,
          returnPickupAt: null,
        },
        now,
      }),
    "failed-precondition",
    "Expected lead time validation to fail.",
  );

  expectHttpsError(
    () =>
      validateTripPackageBookingRules({
        packageDocument,
        payload: {
          outboundPickupAt: new Date("2026-06-01T10:00:00.000Z"),
          mode: TRIP_PACKAGE_BOOKING_MODES.oneWay,
          returnPickupAt: new Date("2026-06-01T11:00:00.000Z"),
        },
        now,
      }),
    "invalid-argument",
    "Expected one-way mode to reject return time.",
  );

  expectHttpsError(
    () =>
      validateTripPackageBookingRules({
        packageDocument,
        payload: {
          outboundPickupAt: new Date("2026-06-01T22:30:00.000Z"),
          mode: TRIP_PACKAGE_BOOKING_MODES.roundTrip,
          returnPickupAt: new Date("2026-06-01T23:10:00.000Z"),
        },
        now,
      }),
    "failed-precondition",
    "Expected cross-day return to fail.",
  );

  expectHttpsError(
    () =>
      validateTripPackageBookingRules({
        packageDocument,
        payload: {
          outboundPickupAt: new Date("2026-06-01T10:00:00.000Z"),
          mode: TRIP_PACKAGE_BOOKING_MODES.roundTrip,
          returnPickupAt: new Date("2026-06-01T10:20:00.000Z"),
        },
        now,
      }),
    "failed-precondition",
    "Expected minimum return gap validation to fail.",
  );
}

function testDeriveTripPackageBookingStatus(): void {
  const booking = {
    status: TRIP_PACKAGE_BOOKING_STATUSES.confirmed,
    refundStatus: TRIP_PACKAGE_REFUND_STATUSES.none,
  };

  const confirmed = deriveTripPackageBookingStatus({
    booking,
    legs: [
      {
        legType: TRIP_PACKAGE_LEG_TYPES.outbound,
        status: TRIP_PACKAGE_LEG_STATUSES.reserved,
      },
    ],
  });
  assert(
    confirmed === TRIP_PACKAGE_BOOKING_STATUSES.confirmed,
    "Expected reserved outbound to keep booking confirmed.",
  );

  const partiallyUsed = deriveTripPackageBookingStatus({
    booking,
    legs: [
      {
        legType: TRIP_PACKAGE_LEG_TYPES.outbound,
        status: TRIP_PACKAGE_LEG_STATUSES.completed,
      },
      {
        legType: TRIP_PACKAGE_LEG_TYPES.return,
        status: TRIP_PACKAGE_LEG_STATUSES.reserved,
      },
    ],
  });
  assert(
    partiallyUsed === TRIP_PACKAGE_BOOKING_STATUSES.partiallyUsed,
    "Expected completed outbound with active return to be partially used.",
  );

  const completed = deriveTripPackageBookingStatus({
    booking,
    legs: [
      {
        legType: TRIP_PACKAGE_LEG_TYPES.outbound,
        status: TRIP_PACKAGE_LEG_STATUSES.completed,
      },
      {
        legType: TRIP_PACKAGE_LEG_TYPES.return,
        status: TRIP_PACKAGE_LEG_STATUSES.completed,
      },
    ],
  });
  assert(
    completed === TRIP_PACKAGE_BOOKING_STATUSES.completed,
    "Expected all active legs completed to complete booking.",
  );

  const partiallyCancelled = deriveTripPackageBookingStatus({
    booking: {
      ...booking,
      refundStatus: TRIP_PACKAGE_REFUND_STATUSES.partial,
    },
    legs: [
      {
        legType: TRIP_PACKAGE_LEG_TYPES.outbound,
        status: TRIP_PACKAGE_LEG_STATUSES.completed,
      },
      {
        legType: TRIP_PACKAGE_LEG_TYPES.return,
        status: TRIP_PACKAGE_LEG_STATUSES.cancelled,
      },
    ],
  });
  assert(
    partiallyCancelled === TRIP_PACKAGE_BOOKING_STATUSES.partiallyCancelled,
    "Expected partial refund to win over derived leg state.",
  );

  const opsException = deriveTripPackageBookingStatus({
    booking,
    legs: [
      {
        legType: TRIP_PACKAGE_LEG_TYPES.outbound,
        status: TRIP_PACKAGE_LEG_STATUSES.opsException,
      },
    ],
  });
  assert(
    opsException === TRIP_PACKAGE_BOOKING_STATUSES.opsException,
    "Expected ops exception leg to force booking opsException.",
  );
}

function testDeterministicIds(): void {
  const reservationId = buildTripPackageReservationId({
    bookingId: "booking_1",
    legType: TRIP_PACKAGE_LEG_TYPES.outbound,
  });
  const tripId = buildTripPackageTripId({
    bookingId: "booking_1",
    legType: TRIP_PACKAGE_LEG_TYPES.outbound,
  });
  const taskId = buildTripPackageTaskId({
    bookingId: "booking_1",
    legType: TRIP_PACKAGE_LEG_TYPES.outbound,
  });
  const repeatedTaskId = buildTripPackageTaskId({
    bookingId: "booking_1",
    legType: TRIP_PACKAGE_LEG_TYPES.outbound,
  });
  const returnTaskId = buildTripPackageTaskId({
    bookingId: "booking_1",
    legType: TRIP_PACKAGE_LEG_TYPES.return,
  });

  assert(
    reservationId === "pkg_booking_1_outbound",
    "Expected reservation id to be deterministic.",
  );
  assert(
    tripId === reservationId,
    "Expected trip id to match reservation id for package legs.",
  );
  assert(taskId === repeatedTaskId, "Expected task id to be stable.");
  assert(taskId !== returnTaskId, "Expected task id to vary by leg type.");
}

function main(): void {
  testResolveTripPackageBookingAmount();
  testBuildTripPackageLegPlans();
  testValidateTripPackageBookingRules();
  testDeriveTripPackageBookingStatus();
  testDeterministicIds();
  // eslint-disable-next-line no-console
  console.log("trip package policy tests passed.");
}

main();
