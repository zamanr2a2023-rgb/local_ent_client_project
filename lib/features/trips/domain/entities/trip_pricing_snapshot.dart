class TripPricingSnapshot {
  final int baseCents;
  final int perKmCents;
  final int perMinCents;
  final int perWaitMinCents;
  final Map<String, double> multipliers;
  final int? estimatedTotalCents;

  const TripPricingSnapshot({
    required this.baseCents,
    required this.perKmCents,
    required this.perMinCents,
    required this.perWaitMinCents,
    this.multipliers = const {},
    this.estimatedTotalCents,
  });
}
