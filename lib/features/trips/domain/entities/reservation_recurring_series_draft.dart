class ReservationRecurringSeriesDraft {
  const ReservationRecurringSeriesDraft({
    this.seriesId,
    required this.name,
    required this.timeZone,
    required this.daysOfWeek,
    required this.endDate,
    required this.reminderOffsetsMinutes,
    required this.notifyAtStart,
  });

  final String? seriesId;
  final String name;
  final String timeZone;
  final List<int> daysOfWeek;
  final DateTime endDate;
  final List<int> reminderOffsetsMinutes;
  final bool notifyAtStart;

  ReservationRecurringSeriesDraft copyWith({
    String? seriesId,
    String? name,
    String? timeZone,
    List<int>? daysOfWeek,
    DateTime? endDate,
    List<int>? reminderOffsetsMinutes,
    bool? notifyAtStart,
  }) {
    return ReservationRecurringSeriesDraft(
      seriesId: seriesId ?? this.seriesId,
      name: name ?? this.name,
      timeZone: timeZone ?? this.timeZone,
      daysOfWeek: daysOfWeek ?? this.daysOfWeek,
      endDate: endDate ?? this.endDate,
      reminderOffsetsMinutes:
          reminderOffsetsMinutes ?? this.reminderOffsetsMinutes,
      notifyAtStart: notifyAtStart ?? this.notifyAtStart,
    );
  }
}
