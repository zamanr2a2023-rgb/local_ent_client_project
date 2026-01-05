class TariffMultipliers {
  const TariffMultipliers({
    required this.holidayMultiplier,
    required this.timeBandMultiplier,
    required this.weekdayMultiplier,
  });

  final double holidayMultiplier;
  final double timeBandMultiplier;
  final double weekdayMultiplier;
}
