import '../../../../core/domain/value_objects/money.dart';
import 'trip_package_meeting_point.dart';
import 'trip_package_meeting_point_mode.dart';
import 'trip_package_slot_definition.dart';
import 'trip_package_weekday.dart';

class TripPackageSnapshot {
  const TripPackageSnapshot({
    required this.packageId,
    required this.snapshotVersion,
    required this.name,
    required this.photoUrl,
    required this.destinationLabel,
    required this.description,
    required this.experience,
    required this.activities,
    required this.includesText,
    required this.excludesText,
    required this.recommendationsText,
    required this.bookingAdvice,
    required this.timeZone,
    required this.operatingWeekdays,
    required this.slotDefinitions,
    required this.pricePerSeat,
    required this.defaultSeatsTotal,
    required this.defaultMinimumConfirmedSeats,
    required this.minimumConfirmedSeatsDeadlineOffsetMinutes,
    required this.defaultReminderOffsetMinutes,
    required this.meetingPointMode,
    this.fixedMeetingPoint,
  });

  final String packageId;
  final int snapshotVersion;
  final String name;
  final String photoUrl;
  final String destinationLabel;
  final String description;
  final String experience;
  final String activities;
  final String includesText;
  final String excludesText;
  final String recommendationsText;
  final String bookingAdvice;
  final String timeZone;
  final List<TripPackageWeekday> operatingWeekdays;
  final List<TripPackageSlotDefinition> slotDefinitions;
  final Money pricePerSeat;
  final int defaultSeatsTotal;
  final int defaultMinimumConfirmedSeats;
  final int minimumConfirmedSeatsDeadlineOffsetMinutes;
  final int defaultReminderOffsetMinutes;
  final TripPackageMeetingPointMode meetingPointMode;
  final TripPackageMeetingPoint? fixedMeetingPoint;
}
