class ReminderOffsetPolicy {
  const ReminderOffsetPolicy._();

  static const int minMinutes = 1;
  static const int maxWriteMinutes = 60;
  static const int maxLegacyReadMinutes = 180;
  static const int maxOffsetsPerEntity = 5;

  static const int defaultEventOffsetMinutes = 15;
  static const int defaultRecurringReservationOffsetMinutes = 30;

  static bool isWriteOffsetAllowed(int value) {
    return value >= minMinutes && value <= maxWriteMinutes;
  }

  static bool isLegacyReadableOffset(int value) {
    return value >= minMinutes && value <= maxLegacyReadMinutes;
  }
}
