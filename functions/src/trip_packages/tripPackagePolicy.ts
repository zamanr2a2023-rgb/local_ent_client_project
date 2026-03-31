import { createHash } from "node:crypto";

export const TRIP_PACKAGE_OPERATION_TIMEZONE = "Europe/Lisbon";
export const TRIP_PACKAGE_MIN_BOOKING_LEAD_MINUTES = 15;
export const TRIP_PACKAGE_CLIENT_CANCELLATION_WINDOW_MINUTES = 60;
export const TRIP_PACKAGE_ASSIGNMENT_WINDOW_LEAD_MINUTES = 60;
export const TRIP_PACKAGE_ASSIGNMENT_RETRY_MINUTES = 15;
export const TRIP_PACKAGE_ACTIVATION_LEAD_MINUTES = 15;

export const TRIP_PACKAGE_BOOKING_STATUSES = {
  confirmed: "confirmed",
  cancelled: "cancelled",
  completed: "completed",
} as const;

export type TripPackageBookingStatus =
  (typeof TRIP_PACKAGE_BOOKING_STATUSES)[keyof typeof TRIP_PACKAGE_BOOKING_STATUSES];

export const TRIP_PACKAGE_REFUND_STATUSES = {
  none: "none",
  full: "full",
} as const;

export type TripPackageRefundStatus =
  (typeof TRIP_PACKAGE_REFUND_STATUSES)[keyof typeof TRIP_PACKAGE_REFUND_STATUSES];

export const TRIP_PACKAGE_CANCELLATION_REASON_CODES = {
  clientCancelled: "client_cancelled",
  operationalPreExecutionFailed: "operational_pre_execution_failed",
  adminCancelled: "admin_cancelled",
  packageDeleted: "package_deleted",
} as const;

export type TripPackageCancellationReasonCode =
  (typeof TRIP_PACKAGE_CANCELLATION_REASON_CODES)[
    keyof typeof TRIP_PACKAGE_CANCELLATION_REASON_CODES
  ];

export function buildTripPackageAssignmentWindowStartsAt(
  scheduledAt: Date,
): Date {
  return new Date(
    scheduledAt.getTime() -
      TRIP_PACKAGE_ASSIGNMENT_WINDOW_LEAD_MINUTES * 60 * 1000,
  );
}

export function buildTripPackageActivationAt(scheduledAt: Date): Date {
  return new Date(
    scheduledAt.getTime() - TRIP_PACKAGE_ACTIVATION_LEAD_MINUTES * 60 * 1000,
  );
}

export function buildNextTripPackageAssignmentAttemptAt(
  baseAt: Date,
): Date {
  return new Date(
    baseAt.getTime() + TRIP_PACKAGE_ASSIGNMENT_RETRY_MINUTES * 60 * 1000,
  );
}

export function buildTripPackageClientCancellationClosesAt(
  scheduledAt: Date,
): Date {
  return new Date(
    scheduledAt.getTime() -
      TRIP_PACKAGE_CLIENT_CANCELLATION_WINDOW_MINUTES * 60 * 1000,
  );
}

export function isTripPackagePurchaseAllowed(params: {
  scheduledAt: Date;
  now: Date;
}): boolean {
  const { scheduledAt, now } = params;
  return (
    scheduledAt.getTime() >=
    now.getTime() + TRIP_PACKAGE_MIN_BOOKING_LEAD_MINUTES * 60 * 1000
  );
}

export function canClientCancelTripPackageBooking(params: {
  clientCancellationClosesAt: Date;
  now: Date;
}): boolean {
  const { clientCancellationClosesAt, now } = params;
  return now.getTime() < clientCancellationClosesAt.getTime();
}

export function buildTripPackageBookingOperationId(params: {
  clientId: string;
  idempotencyKey: string;
}): string {
  const { clientId, idempotencyKey } = params;
  return (
    `trip_package_booking_operation_${sanitizeIdSegment(clientId)}_` +
    sanitizeIdSegment(idempotencyKey)
  );
}

export function buildTripPackageBookingRequestHash(value: unknown): string {
  return createHash("sha256").update(JSON.stringify(value)).digest("hex");
}

export function buildTripPackageChargeLedgerId(bookingId: string): string {
  return `trip_package_booking_${bookingId}_charge`;
}

export function buildTripPackageRefundLedgerId(bookingId: string): string {
  return `trip_package_booking_${bookingId}_refund_full`;
}

export function buildTripPackageTripId(bookingId: string): string {
  return `pkg_${sanitizeIdSegment(bookingId)}`;
}

function sanitizeIdSegment(value: string): string {
  return value.trim().replace(/[^a-zA-Z0-9:_-]/g, "_");
}
