enum TariffMultiplierType { dayOfWeek, timeRange, holiday }

class TariffTimeRange {
  final int startMinutes;
  final int endMinutes;

  const TariffTimeRange({
    required this.startMinutes,
    required this.endMinutes,
  });

  bool containsMinute(int minutes) {
    if (startMinutes <= endMinutes) {
      return minutes >= startMinutes && minutes < endMinutes;
    }
    return minutes >= startMinutes || minutes < endMinutes;
  }
}

class TariffMultiplierRule {
  final String id;
  final TariffMultiplierType type;
  final double multiplier;
  final List<int> daysOfWeek;
  final TariffTimeRange? timeRange;
  final List<DateTime> holidayDates;

  const TariffMultiplierRule({
    required this.id,
    required this.type,
    required this.multiplier,
    this.daysOfWeek = const [],
    this.timeRange,
    this.holidayDates = const [],
  });
}
