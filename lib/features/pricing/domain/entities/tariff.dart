class Tariff {
  final String id;
  final int baseCents;
  final int perKmCents;
  final int perMinCents;
  final int perWaitMinCents;
  final Map<String, double> multipliers;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Tariff({
    required this.id,
    required this.baseCents,
    required this.perKmCents,
    required this.perMinCents,
    required this.perWaitMinCents,
    this.multipliers = const {},
    this.createdAt,
    this.updatedAt,
  });
}
