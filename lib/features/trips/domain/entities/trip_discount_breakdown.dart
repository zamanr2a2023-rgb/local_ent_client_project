class TripDiscountBreakdown {
  final double? discountPercentGlobal;
  final double? discountPercentByDistance;
  final int? discountFixedMinor;
  final int discountGlobalMinor;
  final int discountDistanceMinor;
  final int discountFixedMinorApplied;
  final int discountTotalMinor;

  const TripDiscountBreakdown({
    this.discountPercentGlobal,
    this.discountPercentByDistance,
    this.discountFixedMinor,
    required this.discountGlobalMinor,
    required this.discountDistanceMinor,
    required this.discountFixedMinorApplied,
    required this.discountTotalMinor,
  });
}
