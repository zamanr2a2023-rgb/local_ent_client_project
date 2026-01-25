class TripDiscountBreakdown {
  final double? discountPercentGlobal;
  final double? discountPercentByTime;
  final double? discountPercentByDistance;
  final int? discountFixedCents;
  final int discountGlobalCents;
  final int discountTimeCents;
  final int discountDistanceCents;
  final int discountFixedCentsApplied;
  final int discountTotalCents;

  const TripDiscountBreakdown({
    this.discountPercentGlobal,
    this.discountPercentByTime,
    this.discountPercentByDistance,
    this.discountFixedCents,
    required this.discountGlobalCents,
    required this.discountTimeCents,
    required this.discountDistanceCents,
    required this.discountFixedCentsApplied,
    required this.discountTotalCents,
  });
}
