class TariffConfig {
  const TariffConfig({
    required this.id,
    required this.baseFareCents,
    required this.perKilometerCents,
    required this.perMinuteCents,
    required this.waitingPerMinuteCents,
    required this.penaltyCents,
    required this.minimumFareCents,
    required this.cancellationFeeCents,
    required this.cancellationFeeBeforeArrivalCents,
    required this.cancellationFeeAfterArrivalCents,
    required this.noShowWaitingThresholdMinutes,
    required this.noShowFeeCents,
    required this.currencyCode,
  });

  final String id;
  final int baseFareCents;
  final int perKilometerCents;
  final int perMinuteCents;
  final int waitingPerMinuteCents;
  final int penaltyCents;
  final int minimumFareCents;
  final int cancellationFeeCents;
  final int cancellationFeeBeforeArrivalCents;
  final int cancellationFeeAfterArrivalCents;
  final int noShowWaitingThresholdMinutes;
  final int noShowFeeCents;
  final String currencyCode;

  TariffConfig copyWith({
    int? baseFareCents,
    int? perKilometerCents,
    int? perMinuteCents,
    int? waitingPerMinuteCents,
    int? penaltyCents,
    int? minimumFareCents,
    int? cancellationFeeCents,
    int? cancellationFeeBeforeArrivalCents,
    int? cancellationFeeAfterArrivalCents,
    int? noShowWaitingThresholdMinutes,
    int? noShowFeeCents,
    String? currencyCode,
  }) {
    return TariffConfig(
      id: id,
      baseFareCents: baseFareCents ?? this.baseFareCents,
      perKilometerCents: perKilometerCents ?? this.perKilometerCents,
      perMinuteCents: perMinuteCents ?? this.perMinuteCents,
      waitingPerMinuteCents: waitingPerMinuteCents ?? this.waitingPerMinuteCents,
      penaltyCents: penaltyCents ?? this.penaltyCents,
      minimumFareCents: minimumFareCents ?? this.minimumFareCents,
      cancellationFeeCents: cancellationFeeCents ?? this.cancellationFeeCents,
      cancellationFeeBeforeArrivalCents: cancellationFeeBeforeArrivalCents ??
          this.cancellationFeeBeforeArrivalCents,
      cancellationFeeAfterArrivalCents:
          cancellationFeeAfterArrivalCents ?? this.cancellationFeeAfterArrivalCents,
      noShowWaitingThresholdMinutes: noShowWaitingThresholdMinutes ??
          this.noShowWaitingThresholdMinutes,
      noShowFeeCents: noShowFeeCents ?? this.noShowFeeCents,
      currencyCode: currencyCode ?? this.currencyCode,
    );
  }
}
