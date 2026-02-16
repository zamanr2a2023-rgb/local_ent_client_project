class TripDiscountBreakdown {
  final double? discountPercentGlobal;
  final double? discountPercentByTime;
  final double? discountPercentByDistance;
  final int? discountFixedMinor;
  final int discountGlobalMinor;
  final int discountTimeMinor;
  final int discountDistanceMinor;
  final int discountFixedMinorApplied;
  final int discountTotalMinor;

  const TripDiscountBreakdown({
    this.discountPercentGlobal,
    this.discountPercentByTime,
    this.discountPercentByDistance,
    this.discountFixedMinor,
    required this.discountGlobalMinor,
    required this.discountTimeMinor,
    required this.discountDistanceMinor,
    required this.discountFixedMinorApplied,
    required this.discountTotalMinor,
  });
}
