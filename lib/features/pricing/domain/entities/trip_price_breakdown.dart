class TripPriceBreakdown {
  const TripPriceBreakdown({
    required this.baseMinor,
    required this.distanceMinor,
    required this.subtotalMinor,
    required this.multiplier,
    required this.multiplierId,
    required this.transportMultiplier,
    required this.timeRangeRuleId,
    required this.timeRangeMultiplier,
    required this.holidayRuleId,
    required this.holidayMultiplier,
    required this.evaluationTimestamp,
    required this.evaluationTimeZone,
    required this.multiplierChargeMinor,
    required this.totalMinor,
    required this.distanceKm,
    required this.durationMinutes,
  });

  final int baseMinor;
  final int distanceMinor;
  final int subtotalMinor;
  final double multiplier;
  final String multiplierId;
  final double transportMultiplier;
  final String? timeRangeRuleId;
  final double? timeRangeMultiplier;
  final String? holidayRuleId;
  final double? holidayMultiplier;
  final DateTime evaluationTimestamp;
  final String evaluationTimeZone;
  final int multiplierChargeMinor;
  final int totalMinor;
  final double distanceKm;
  final int durationMinutes;
}
