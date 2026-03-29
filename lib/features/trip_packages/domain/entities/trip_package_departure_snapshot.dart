import 'trip_package_cancellation.dart';
import 'trip_package_meeting_point.dart';
import 'trip_package_meeting_point_status.dart';

class TripPackageDepartureSnapshot {
  const TripPackageDepartureSnapshot({
    required this.departureId,
    required this.timeZone,
    required this.localDayKey,
    required this.slotId,
    required this.slotLabel,
    required this.startsAt,
    required this.endsAt,
    required this.bookingClosesAt,
    required this.minimumConfirmedSeatsDeadlineAt,
    required this.reminderAt,
    required this.seatsTotal,
    required this.minimumConfirmedSeats,
    required this.meetingPointStatus,
    this.meetingPoint,
    this.cancellation,
  });

  final String departureId;
  final String timeZone;
  final String localDayKey;
  final String slotId;
  final String slotLabel;
  final DateTime startsAt;
  final DateTime endsAt;
  final DateTime bookingClosesAt;
  final DateTime minimumConfirmedSeatsDeadlineAt;
  final DateTime reminderAt;
  final int seatsTotal;
  final int minimumConfirmedSeats;
  final TripPackageMeetingPointStatus meetingPointStatus;
  final TripPackageMeetingPoint? meetingPoint;
  final TripPackageCancellation? cancellation;
}
