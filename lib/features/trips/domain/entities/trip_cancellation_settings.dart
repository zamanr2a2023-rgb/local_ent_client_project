class TripCancellationSettings {
  final int preArrivalFeeCents;
  final int postArrivalFeeCents;
  final int noShowFeeCents;
  final int noShowMinutes;

  const TripCancellationSettings({
    required this.preArrivalFeeCents,
    required this.postArrivalFeeCents,
    required this.noShowFeeCents,
    required this.noShowMinutes,
  });

  const TripCancellationSettings.defaults()
      : preArrivalFeeCents = 0,
        postArrivalFeeCents = 0,
        noShowFeeCents = 0,
        noShowMinutes = 10;
}
