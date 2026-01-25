class TripReceipt {
  final int baseCents;
  final int distanceChargeCents;
  final int timeChargeCents;
  final int waitChargeCents;
  final int penaltiesCents;
  final double multiplier;
  final int multiplierChargeCents;
  final int totalCents;
  final double totalDistanceKm;
  final int totalMinutes;
  final int totalWaitMinutes;
  final bool hasMeteringData;

  const TripReceipt({
    required this.baseCents,
    required this.distanceChargeCents,
    required this.timeChargeCents,
    required this.waitChargeCents,
    required this.penaltiesCents,
    required this.multiplier,
    required this.multiplierChargeCents,
    required this.totalCents,
    required this.totalDistanceKm,
    required this.totalMinutes,
    required this.totalWaitMinutes,
    required this.hasMeteringData,
  });
}
