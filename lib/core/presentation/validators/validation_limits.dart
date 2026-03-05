import '../../domain/value_objects/reminder_offset_policy.dart';

class ValidationLimits {
  const ValidationLimits._();

  static const int nameMinLength = 2;
  static const int nameMaxLength = 120;

  static const int genericTextMaxLength = 500;
  static const int supportNoteMaxLength = 500;
  static const int reasonMinLength = 3;
  static const int reasonMaxLength = 240;

  static const int phoneMinDigits = 7;
  static const int phoneMaxDigits = 15;

  static const int plateMinLength = 2;
  static const int plateMaxLength = 16;

  static const int vehicleCapacityMin = 1;
  static const int vehicleCapacityMax = 100;

  static const int minutesMin = 0;
  static const int minutesMax = 1440;
  static const int noShowMinutesMin = 1;
  static const int noShowMinutesMax = 120;

  static const int maxMoneyMinor = 999999999;

  static const int tariffBaseMaxMinor = 100000000;
  static const int tariffPerKmMaxMinor = 10000000;
  static const int tariffPerMinuteMaxMinor = 1000000;

  static const String multiplierMin = '0.50';
  static const String multiplierMax = '10.00';

  static const int eventTargetMax = 200;
  static const int eventReminderMinMinutes = ReminderOffsetPolicy.minMinutes;
  static const int eventReminderMaxMinutes =
      ReminderOffsetPolicy.maxWriteMinutes;
}
