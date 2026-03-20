const europeLisbonTimeZone = 'Europe/Lisbon';

class EuropeLisbonTime {
  const EuropeLisbonTime({
    required this.year,
    required this.month,
    required this.day,
    required this.hour,
    required this.minute,
    required this.second,
    required this.offset,
    required this.abbreviation,
  });

  final int year;
  final int month;
  final int day;
  final int hour;
  final int minute;
  final int second;
  final Duration offset;
  final String abbreviation;

  int get minutesSinceMidnight => (hour * 60) + minute;

  DateTime get localDay => DateTime(year, month, day);
}

EuropeLisbonTime projectInstantToEuropeLisbon(DateTime instant) {
  final utc = instant.toUtc();
  final isDst = _isEuropeLisbonDst(utc);
  final offset = Duration(hours: isDst ? 1 : 0);
  final local = utc.add(offset);
  return EuropeLisbonTime(
    year: local.year,
    month: local.month,
    day: local.day,
    hour: local.hour,
    minute: local.minute,
    second: local.second,
    offset: offset,
    abbreviation: isDst ? 'WEST' : 'WET',
  );
}

bool _isEuropeLisbonDst(DateTime utcInstant) {
  final year = utcInstant.year;
  final start = _lastSundayTransitionUtc(year, 3);
  final end = _lastSundayTransitionUtc(year, 10);
  return !utcInstant.isBefore(start) && utcInstant.isBefore(end);
}

DateTime _lastSundayTransitionUtc(int year, int month) {
  final lastDay = DateTime.utc(year, month + 1, 0);
  final daysSinceSunday = lastDay.weekday % DateTime.daysPerWeek;
  final lastSunday = lastDay.subtract(Duration(days: daysSinceSunday));
  return DateTime.utc(year, month, lastSunday.day, 1);
}
