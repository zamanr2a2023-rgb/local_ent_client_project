class TariffConfig {
  const TariffConfig({
    required this.id,
    required this.baseFareCents,
    required this.perKilometerCents,
    required this.perMinuteCents,
    required this.minimumFareCents,
    required this.cancellationFeeCents,
    required this.currencyCode,
  });

  final String id;
  final int baseFareCents;
  final int perKilometerCents;
  final int perMinuteCents;
  final int minimumFareCents;
  final int cancellationFeeCents;
  final String currencyCode;

  TariffConfig copyWith({
    int? baseFareCents,
    int? perKilometerCents,
    int? perMinuteCents,
    int? minimumFareCents,
    int? cancellationFeeCents,
    String? currencyCode,
  }) {
    return TariffConfig(
      id: id,
      baseFareCents: baseFareCents ?? this.baseFareCents,
      perKilometerCents: perKilometerCents ?? this.perKilometerCents,
      perMinuteCents: perMinuteCents ?? this.perMinuteCents,
      minimumFareCents: minimumFareCents ?? this.minimumFareCents,
      cancellationFeeCents: cancellationFeeCents ?? this.cancellationFeeCents,
      currencyCode: currencyCode ?? this.currencyCode,
    );
  }
}
