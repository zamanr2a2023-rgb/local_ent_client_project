class TariffPenaltyFees {
  final int lateCancellationCents;
  final int noShowCents;

  const TariffPenaltyFees({
    required this.lateCancellationCents,
    required this.noShowCents,
  });

  const TariffPenaltyFees.empty()
      : lateCancellationCents = 0,
        noShowCents = 0;
}
