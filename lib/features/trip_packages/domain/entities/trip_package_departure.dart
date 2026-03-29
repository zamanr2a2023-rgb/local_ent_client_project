import 'trip_package_cancellation.dart';
import 'trip_package_departure_availability.dart';
import 'trip_package_departure_status.dart';
import 'trip_package_meeting_point.dart';
import 'trip_package_meeting_point_status.dart';
import 'trip_package_snapshot.dart';

class TripPackageDeparture {
  const TripPackageDeparture({
    required this.id,
    required this.packageId,
    required this.templateSnapshotVersion,
    required this.templateSnapshot,
    required this.timeZone,
    required this.localDayKey,
    required this.slotId,
    required this.slotLabel,
    required this.startsAt,
    required this.endsAt,
    required this.bookingClosesAt,
    required this.minimumConfirmedSeatsDeadlineAt,
    required this.reminderAt,
    required this.status,
    required this.seatsTotal,
    required this.seatsBooked,
    required this.seatsRemaining,
    required this.minimumConfirmedSeats,
    required this.meetingPointStatus,
    this.meetingPoint,
    this.cancellation,
    this.serviceRunId,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String packageId;
  final int templateSnapshotVersion;
  final TripPackageSnapshot templateSnapshot;
  final String timeZone;
  final String localDayKey;
  final String slotId;
  final String slotLabel;
  final DateTime startsAt;
  final DateTime endsAt;
  final DateTime bookingClosesAt;
  final DateTime minimumConfirmedSeatsDeadlineAt;
  final DateTime reminderAt;
  final TripPackageDepartureStatus status;
  final int seatsTotal;
  final int seatsBooked;
  final int seatsRemaining;
  final int minimumConfirmedSeats;
  final TripPackageMeetingPointStatus meetingPointStatus;
  final TripPackageMeetingPoint? meetingPoint;
  final TripPackageCancellation? cancellation;
  final String? serviceRunId;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  TripPackageDepartureAvailability availabilityAt(DateTime now) {
    if (status != TripPackageDepartureStatus.scheduled) {
      return TripPackageDepartureAvailability.closed;
    }
    if (!now.isBefore(bookingClosesAt)) {
      return TripPackageDepartureAvailability.closed;
    }
    if (seatsRemaining <= 0) {
      return TripPackageDepartureAvailability.soldOut;
    }
    return TripPackageDepartureAvailability.open;
  }

  double get occupancyRatio {
    if (seatsTotal <= 0) {
      return 0;
    }
    return seatsBooked / seatsTotal;
  }

  bool get isSubjectToConfirmation =>
      status == TripPackageDepartureStatus.scheduled &&
      seatsBooked < minimumConfirmedSeats;
}
