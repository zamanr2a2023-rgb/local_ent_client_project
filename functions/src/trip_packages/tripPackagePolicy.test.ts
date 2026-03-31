import {
  TRIP_PACKAGE_ACTIVATION_LEAD_MINUTES,
  TRIP_PACKAGE_ASSIGNMENT_RETRY_MINUTES,
  TRIP_PACKAGE_ASSIGNMENT_WINDOW_LEAD_MINUTES,
  TRIP_PACKAGE_CANCELLATION_REASON_CODES,
  TRIP_PACKAGE_CLIENT_CANCELLATION_WINDOW_MINUTES,
  TRIP_PACKAGE_MIN_BOOKING_LEAD_MINUTES,
  TRIP_PACKAGE_OPERATION_TIMEZONE,
  buildTripPackageActivationAt,
  buildNextTripPackageAssignmentAttemptAt,
  buildTripPackageAssignmentWindowStartsAt,
  buildTripPackageBookingOperationId,
  buildTripPackageBookingRequestHash,
  buildTripPackageChargeLedgerId,
  buildTripPackageClientCancellationClosesAt,
  buildTripPackageRefundLedgerId,
  buildTripPackageTripId,
  canClientCancelTripPackageBooking,
  isTripPackagePurchaseAllowed,
} from "./tripPackagePolicy";

function assert(condition: boolean, message: string): void {
  if (!condition) {
    throw new Error(message);
  }
}

function testCanonicalConstants(): void {
  assert(
    TRIP_PACKAGE_OPERATION_TIMEZONE === "Europe/Lisbon",
    "Expected package timezone to be Europe/Lisbon.",
  );
  assert(
    TRIP_PACKAGE_MIN_BOOKING_LEAD_MINUTES === 15,
    "Expected 15 minutes booking lead time.",
  );
  assert(
    TRIP_PACKAGE_ASSIGNMENT_WINDOW_LEAD_MINUTES === 60,
    "Expected 60 minutes assignment window lead.",
  );
  assert(
    TRIP_PACKAGE_ASSIGNMENT_RETRY_MINUTES === 15,
    "Expected 15 minutes assignment retry interval.",
  );
  assert(
    TRIP_PACKAGE_CLIENT_CANCELLATION_WINDOW_MINUTES === 60,
    "Expected 60 minutes cancellation window.",
  );
  assert(
    TRIP_PACKAGE_ACTIVATION_LEAD_MINUTES === 15,
    "Expected 15 minutes trip activation lead.",
  );
  assert(
    TRIP_PACKAGE_CANCELLATION_REASON_CODES.operationalPreExecutionFailed ===
      "operational_pre_execution_failed",
    "Expected canonical operational failure code.",
  );
}

function testThresholds(): void {
  const scheduledAt = new Date("2026-06-01T10:00:00.000Z");

  assert(
    buildTripPackageAssignmentWindowStartsAt(scheduledAt).toISOString() ===
      "2026-06-01T09:00:00.000Z",
    "Expected assignment window start at scheduledAt - 60 minutes.",
  );
  assert(
    buildTripPackageActivationAt(scheduledAt).toISOString() ===
      "2026-06-01T09:45:00.000Z",
    "Expected activation at scheduledAt - 15 minutes.",
  );
  assert(
    buildNextTripPackageAssignmentAttemptAt(
      new Date("2026-06-01T09:00:00.000Z"),
    ).toISOString() === "2026-06-01T09:15:00.000Z",
    "Expected next assignment attempt after 15 minutes.",
  );
  assert(
    buildTripPackageClientCancellationClosesAt(scheduledAt).toISOString() ===
      "2026-06-01T09:00:00.000Z",
    "Expected client cancellation cutoff at scheduledAt - 1 hour.",
  );
}

function testPolicies(): void {
  const now = new Date("2026-06-01T09:00:00.000Z");

  assert(
    isTripPackagePurchaseAllowed({
      scheduledAt: new Date("2026-06-01T09:15:00.000Z"),
      now,
    }),
    "Expected purchase to be allowed exactly at the lead threshold.",
  );
  assert(
    !isTripPackagePurchaseAllowed({
      scheduledAt: new Date("2026-06-01T09:14:59.000Z"),
      now,
    }),
    "Expected purchase to be rejected before the lead threshold.",
  );
  assert(
    canClientCancelTripPackageBooking({
      clientCancellationClosesAt: new Date("2026-06-01T10:00:00.000Z"),
      now,
    }),
    "Expected client cancellation before cutoff.",
  );
  assert(
    !canClientCancelTripPackageBooking({
      clientCancellationClosesAt: new Date("2026-06-01T09:00:00.000Z"),
      now,
    }),
    "Expected cancellation to close exactly at cutoff.",
  );
}

function testDeterministicIdentifiers(): void {
  assert(
    buildTripPackageChargeLedgerId("booking_1") ===
      "trip_package_booking_booking_1_charge",
    "Expected deterministic charge ledger id.",
  );
  assert(
    buildTripPackageRefundLedgerId("booking_1") ===
      "trip_package_booking_booking_1_refund_full",
    "Expected deterministic refund ledger id.",
  );
  assert(
    buildTripPackageTripId("booking 1") === "pkg_booking_1",
    "Expected deterministic trip id sanitization.",
  );
  assert(
    buildTripPackageBookingOperationId({
      clientId: "client 1",
      idempotencyKey: "idem key",
    }) ===
      "trip_package_booking_operation_client_1_idem_key",
    "Expected deterministic operation id sanitization.",
  );
  assert(
    buildTripPackageBookingRequestHash({
      packageId: "package_1",
      scheduledAt: "2026-06-01T10:00:00.000Z",
    }).length === 64,
    "Expected SHA-256 request hash.",
  );
}

async function main(): Promise<void> {
  testCanonicalConstants();
  testThresholds();
  testPolicies();
  testDeterministicIdentifiers();
  // eslint-disable-next-line no-console
  console.log("tripPackagePolicy tests passed.");
}

main().catch((error) => {
  // eslint-disable-next-line no-console
  console.error(error);
  throw error;
});
