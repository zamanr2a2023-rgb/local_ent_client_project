class TripPackageCancellation {
  const TripPackageCancellation({
    required this.reasonCode,
    this.cancelledAt,
    this.cancelledBy,
  });

  final String reasonCode;
  final DateTime? cancelledAt;
  final String? cancelledBy;
}
