class TripPricingSnapshot {
  final int baseCents;
  final int perKmCents;
  final int perMinCents;
  final int perWaitMinCents;
  final int lateCancellationFeeCents;
  final int noShowFeeCents;
  final String? appliedMultiplierId;
  final double appliedMultiplier;
  final String? pricingScheduleId;
  final String? specialDayId;
  final Map<String, double> multipliers;
  final int? estimatedTotalCents;

  const TripPricingSnapshot({
    required this.baseCents,
    required this.perKmCents,
    required this.perMinCents,
    required this.perWaitMinCents,
    required this.lateCancellationFeeCents,
    required this.noShowFeeCents,
    this.appliedMultiplierId,
    this.appliedMultiplier = 1,
    this.pricingScheduleId,
    this.specialDayId,
    this.multipliers = const {},
    this.estimatedTotalCents,
  });
}
