class ReservationRecurrenceMetadata {
  const ReservationRecurrenceMetadata({
    required this.seriesId,
    required this.seriesName,
    required this.timeZone,
    required this.occurrenceKey,
    required this.localDateKey,
    required this.localTime,
    required this.reminderOffsetsMinutes,
    required this.notifyAtStart,
    this.daysOfWeek = const <int>[],
    this.startDateLocal,
    this.endDateLocal,
  });

  final String seriesId;
  final String seriesName;
  final String timeZone;
  final String occurrenceKey;
  final String localDateKey;
  final String localTime;
  final List<int> reminderOffsetsMinutes;
  final bool notifyAtStart;
  final List<int> daysOfWeek;
  final String? startDateLocal;
  final String? endDateLocal;
}
