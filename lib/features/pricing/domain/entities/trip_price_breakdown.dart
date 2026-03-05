class TripPriceBreakdown {
  const TripPriceBreakdown({
    required this.baseMinor,
    required this.distanceMinor,
    required this.timeMinor,
    required this.subtotalMinor,
    required this.multiplier,
    required this.multiplierId,
    required this.multiplierChargeMinor,
    required this.totalMinor,
    required this.distanceKm,
    required this.durationMinutes,
  });

  final int baseMinor;
  final int distanceMinor;
  final int timeMinor;
  final int subtotalMinor;
  final double multiplier;
  final String? multiplierId;
  final int multiplierChargeMinor;
  final int totalMinor;
  final double distanceKm;
  final int durationMinutes;
}
