import 'package:local_transport/core/domain/value_objects/money.dart';
import 'package:local_transport/features/trip_packages/domain/entities/trip_package.dart';
import 'package:local_transport/features/trip_packages/domain/entities/trip_package_departure.dart';
import 'package:local_transport/features/trip_packages/domain/entities/trip_package_departure_status.dart';
import 'package:local_transport/features/trip_packages/domain/entities/trip_package_meeting_point.dart';
import 'package:local_transport/features/trip_packages/domain/entities/trip_package_meeting_point_mode.dart';
import 'package:local_transport/features/trip_packages/domain/entities/trip_package_meeting_point_status.dart';
import 'package:local_transport/features/trip_packages/domain/entities/trip_package_slot_definition.dart';
import 'package:local_transport/features/trip_packages/domain/entities/trip_package_snapshot.dart';
import 'package:local_transport/features/trip_packages/domain/entities/trip_package_weekday.dart';
import 'package:local_transport/features/trips/domain/entities/trip_location.dart';

TripPackage buildTestTripPackage({
  String id = 'package-1',
  String name = 'Cachoeira',
  String destinationLabel = 'Tarrafal',
  String description =
      'Experiencia de dia inteiro com trilhos e paragens guiadas.',
  TripPackageMeetingPointMode meetingPointMode =
      TripPackageMeetingPointMode.definedLater,
  TripPackageMeetingPoint? fixedMeetingPoint,
  bool isActive = true,
  DateTime? archivedAt,
}) {
  return TripPackage(
    id: id,
    name: name,
    photoUrl: 'https://example.com/package.jpg',
    destinationLabel: destinationLabel,
    description: description,
    experience: description,
    activities: description,
    includesText: description,
    excludesText: description,
    recommendationsText: description,
    bookingAdvice: description,
    timeZone: 'Atlantic/Cape_Verde',
    operatingWeekdays: const <TripPackageWeekday>[
      TripPackageWeekday.saturday,
      TripPackageWeekday.sunday,
    ],
    slotDefinitions: const <TripPackageSlotDefinition>[
      TripPackageSlotDefinition(
        slotId: 'morning',
        label: 'Manha',
        startMinutesLocal: 600,
        endMinutesLocal: 840,
      ),
      TripPackageSlotDefinition(
        slotId: 'afternoon',
        label: 'Tarde',
        startMinutesLocal: 900,
        endMinutesLocal: 1080,
      ),
    ],
    pricePerSeat: const Money(amountMinor: 2500, currency: CurrencyCode.eur),
    defaultSeatsTotal: 10,
    defaultMinimumConfirmedSeats: 4,
    minimumConfirmedSeatsDeadlineOffsetMinutes: 1440,
    defaultReminderOffsetMinutes: 180,
    meetingPointMode: meetingPointMode,
    fixedMeetingPoint: fixedMeetingPoint,
    isActive: isActive,
    snapshotVersion: 3,
    archivedAt: archivedAt,
  );
}

TripPackageDeparture buildTestTripPackageDeparture({
  required String id,
  required String packageId,
  required String slotId,
  required String slotLabel,
  required DateTime startsAt,
  int seatsBooked = 0,
  int seatsTotal = 10,
  int minimumConfirmedSeats = 4,
  TripPackageDepartureStatus status = TripPackageDepartureStatus.scheduled,
  TripPackageMeetingPointStatus meetingPointStatus =
      TripPackageMeetingPointStatus.pending,
  String? meetingPointLabel,
}) {
  final packageSnapshot = _buildSnapshot(packageId: packageId);
  return TripPackageDeparture(
    id: id,
    packageId: packageId,
    templateSnapshotVersion: packageSnapshot.snapshotVersion,
    templateSnapshot: packageSnapshot,
    timeZone: 'Atlantic/Cape_Verde',
    localDayKey: '2026-04-04',
    slotId: slotId,
    slotLabel: slotLabel,
    startsAt: startsAt,
    endsAt: startsAt.add(const Duration(hours: 4)),
    bookingClosesAt: startsAt.subtract(const Duration(hours: 12)),
    minimumConfirmedSeatsDeadlineAt: startsAt.subtract(
      const Duration(hours: 12),
    ),
    reminderAt: startsAt.subtract(const Duration(hours: 3)),
    status: status,
    seatsTotal: seatsTotal,
    seatsBooked: seatsBooked,
    seatsRemaining: seatsTotal - seatsBooked,
    minimumConfirmedSeats: minimumConfirmedSeats,
    meetingPointStatus: meetingPointStatus,
    meetingPoint: meetingPointLabel == null
        ? null
        : TripPackageMeetingPoint(
            label: meetingPointLabel,
            location: const TripLocation(
              latitude: 15.276,
              longitude: -23.752,
              address: 'Tarrafal',
            ),
          ),
  );
}

TripPackageSnapshot _buildSnapshot({
  required String packageId,
}) {
  const description =
      'Experiencia de dia inteiro com trilhos e paragens guiadas.';
  return TripPackageSnapshot(
    packageId: packageId,
    snapshotVersion: 3,
    name: 'Cachoeira',
    photoUrl: 'https://example.com/package.jpg',
    destinationLabel: 'Tarrafal',
    description: description,
    experience: description,
    activities: description,
    includesText: description,
    excludesText: description,
    recommendationsText: description,
    bookingAdvice: description,
    timeZone: 'Atlantic/Cape_Verde',
    operatingWeekdays: const <TripPackageWeekday>[
      TripPackageWeekday.saturday,
      TripPackageWeekday.sunday,
    ],
    slotDefinitions: const <TripPackageSlotDefinition>[
      TripPackageSlotDefinition(
        slotId: 'morning',
        label: 'Manha',
        startMinutesLocal: 600,
        endMinutesLocal: 840,
      ),
      TripPackageSlotDefinition(
        slotId: 'afternoon',
        label: 'Tarde',
        startMinutesLocal: 900,
        endMinutesLocal: 1080,
      ),
    ],
    pricePerSeat: const Money(amountMinor: 2500, currency: CurrencyCode.eur),
    defaultSeatsTotal: 10,
    defaultMinimumConfirmedSeats: 4,
    minimumConfirmedSeatsDeadlineOffsetMinutes: 1440,
    defaultReminderOffsetMinutes: 180,
    meetingPointMode: TripPackageMeetingPointMode.definedLater,
  );
}
