class TripPackageBookingRequest {
  const TripPackageBookingRequest({
    required this.packageId,
    required this.departureId,
    required this.seatCount,
    required this.idempotencyKey,
  });

  final String packageId;
  final String departureId;
  final int seatCount;
  final String idempotencyKey;
}
