import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/domain/value_objects/money.dart';
import '../../../trips/domain/entities/trip_location.dart';
import '../../domain/entities/trip_package.dart';
import '../../domain/entities/trip_package_cancellation.dart';
import '../../domain/entities/trip_package_departure.dart';
import '../../domain/entities/trip_package_departure_snapshot.dart';
import '../../domain/entities/trip_package_departure_status.dart';
import '../../domain/entities/trip_package_meeting_point.dart';
import '../../domain/entities/trip_package_meeting_point_mode.dart';
import '../../domain/entities/trip_package_meeting_point_status.dart';
import '../../domain/entities/trip_package_slot_definition.dart';
import '../../domain/entities/trip_package_snapshot.dart';
import '../../domain/entities/trip_package_weekday.dart';

class TripPackageFirestoreMapper {
  const TripPackageFirestoreMapper();

  TripPackage fromJson(Map<String, dynamic> json, {required String id}) {
    return TripPackage(
      id: id,
      name: _readString(json, 'name'),
      photoUrl: _readString(json, 'photoUrl'),
      destinationLabel: _readString(json, 'destinationLabel'),
      description: _readString(json, 'description'),
      experience: _readString(json, 'experience'),
      activities: _readString(json, 'activities'),
      includesText: _readString(json, 'includesText'),
      excludesText: _readString(json, 'excludesText'),
      recommendationsText: _readString(json, 'recommendationsText'),
      bookingAdvice: _readString(json, 'bookingAdvice'),
      timeZone: _readString(json, 'timeZone'),
      operatingWeekdays: _readWeekdays(json['operatingWeekdays']),
      slotDefinitions: _readSlotDefinitions(json['slotDefinitions']),
      pricePerSeat: Money.fromJson(
        json['pricePerSeat'],
        fieldName: 'tripPackages.pricePerSeat',
      ),
      defaultSeatsTotal: _readInt(json, 'defaultSeatsTotal'),
      defaultMinimumConfirmedSeats: _readInt(
        json,
        'defaultMinimumConfirmedSeats',
      ),
      minimumConfirmedSeatsDeadlineOffsetMinutes: _readInt(
        json,
        'minimumConfirmedSeatsDeadlineOffsetMinutes',
      ),
      defaultReminderOffsetMinutes: _readInt(
        json,
        'defaultReminderOffsetMinutes',
      ),
      meetingPointMode: TripPackageMeetingPointMode.fromCode(
        _readString(json, 'meetingPointMode'),
      ),
      fixedMeetingPoint: _readMeetingPoint(json['fixedMeetingPoint']),
      isActive: json['isActive'] == true,
      snapshotVersion: _readInt(json, 'snapshotVersion', fallback: 1),
      archivedAt: _readDate(json['archivedAt']),
      createdAt: _readDate(json['createdAt']),
      updatedAt: _readDate(json['updatedAt']),
    );
  }

  TripPackageSnapshot snapshotFromJson(Object? value) {
    final json = _asMap(value);
    return TripPackageSnapshot(
      packageId: _readString(json, 'packageId'),
      snapshotVersion: _readInt(json, 'snapshotVersion'),
      name: _readString(json, 'name'),
      photoUrl: _readString(json, 'photoUrl'),
      destinationLabel: _readString(json, 'destinationLabel'),
      description: _readString(json, 'description'),
      experience: _readString(json, 'experience'),
      activities: _readString(json, 'activities'),
      includesText: _readString(json, 'includesText'),
      excludesText: _readString(json, 'excludesText'),
      recommendationsText: _readString(json, 'recommendationsText'),
      bookingAdvice: _readString(json, 'bookingAdvice'),
      timeZone: _readString(json, 'timeZone'),
      operatingWeekdays: _readWeekdays(json['operatingWeekdays']),
      slotDefinitions: _readSlotDefinitions(json['slotDefinitions']),
      pricePerSeat: Money.fromJson(
        json['pricePerSeat'],
        fieldName: 'tripPackageSnapshot.pricePerSeat',
      ),
      defaultSeatsTotal: _readInt(json, 'defaultSeatsTotal'),
      defaultMinimumConfirmedSeats: _readInt(
        json,
        'defaultMinimumConfirmedSeats',
      ),
      minimumConfirmedSeatsDeadlineOffsetMinutes: _readInt(
        json,
        'minimumConfirmedSeatsDeadlineOffsetMinutes',
      ),
      defaultReminderOffsetMinutes: _readInt(
        json,
        'defaultReminderOffsetMinutes',
      ),
      meetingPointMode: TripPackageMeetingPointMode.fromCode(
        _readString(json, 'meetingPointMode'),
      ),
      fixedMeetingPoint: _readMeetingPoint(json['fixedMeetingPoint']),
    );
  }

  TripPackageDeparture fromDepartureJson(
    Map<String, dynamic> json, {
    required String id,
  }) {
    return TripPackageDeparture(
      id: id,
      packageId: _readString(json, 'packageId'),
      templateSnapshotVersion: _readInt(json, 'templateSnapshotVersion'),
      templateSnapshot: snapshotFromJson(json['templateSnapshot']),
      timeZone: _readString(json, 'timeZone'),
      localDayKey: _readString(json, 'localDayKey'),
      slotId: _readString(json, 'slotId'),
      slotLabel: _readString(json, 'slotLabel'),
      startsAt:
          _readDate(json['startsAt']) ?? DateTime.fromMillisecondsSinceEpoch(0),
      endsAt:
          _readDate(json['endsAt']) ?? DateTime.fromMillisecondsSinceEpoch(0),
      bookingClosesAt:
          _readDate(json['bookingClosesAt']) ??
          DateTime.fromMillisecondsSinceEpoch(0),
      minimumConfirmedSeatsDeadlineAt:
          _readDate(json['minimumConfirmedSeatsDeadlineAt']) ??
          DateTime.fromMillisecondsSinceEpoch(0),
      reminderAt:
          _readDate(json['reminderAt']) ??
          DateTime.fromMillisecondsSinceEpoch(0),
      status: TripPackageDepartureStatus.fromCode(_readString(json, 'status')),
      seatsTotal: _readInt(json, 'seatsTotal'),
      seatsBooked: _readInt(json, 'seatsBooked'),
      seatsRemaining: _readInt(json, 'seatsRemaining'),
      minimumConfirmedSeats: _readInt(json, 'minimumConfirmedSeats'),
      meetingPointStatus: TripPackageMeetingPointStatus.fromCode(
        _readString(json, 'meetingPointStatus'),
      ),
      meetingPoint: _readMeetingPoint(json['meetingPoint']),
      cancellation: _readCancellation(json['cancellation']),
      serviceRunId: _readNullableString(json, 'serviceRunId'),
      createdAt: _readDate(json['createdAt']),
      updatedAt: _readDate(json['updatedAt']),
    );
  }

  TripPackageDepartureSnapshot departureSnapshotFromJson(Object? value) {
    final json = _asMap(value);
    return TripPackageDepartureSnapshot(
      departureId: _readString(json, 'departureId'),
      timeZone: _readString(json, 'timeZone'),
      localDayKey: _readString(json, 'localDayKey'),
      slotId: _readString(json, 'slotId'),
      slotLabel: _readString(json, 'slotLabel'),
      startsAt:
          _readDate(json['startsAt']) ?? DateTime.fromMillisecondsSinceEpoch(0),
      endsAt:
          _readDate(json['endsAt']) ?? DateTime.fromMillisecondsSinceEpoch(0),
      bookingClosesAt:
          _readDate(json['bookingClosesAt']) ??
          DateTime.fromMillisecondsSinceEpoch(0),
      minimumConfirmedSeatsDeadlineAt:
          _readDate(json['minimumConfirmedSeatsDeadlineAt']) ??
          DateTime.fromMillisecondsSinceEpoch(0),
      reminderAt:
          _readDate(json['reminderAt']) ??
          DateTime.fromMillisecondsSinceEpoch(0),
      seatsTotal: _readInt(json, 'seatsTotal'),
      minimumConfirmedSeats: _readInt(json, 'minimumConfirmedSeats'),
      meetingPointStatus: TripPackageMeetingPointStatus.fromCode(
        _readString(json, 'meetingPointStatus'),
      ),
      meetingPoint: _readMeetingPoint(json['meetingPoint']),
      cancellation: _readCancellation(json['cancellation']),
    );
  }

  Map<String, dynamic> toCallablePayload({
    required TripPackage value,
  }) {
    return <String, dynamic>{
      'id': value.id,
      'name': value.name.trim(),
      'photoUrl': value.photoUrl.trim(),
      'destinationLabel': value.destinationLabel.trim(),
      'description': value.description.trim(),
      'experience': value.experience.trim(),
      'activities': value.activities.trim(),
      'includesText': value.includesText.trim(),
      'excludesText': value.excludesText.trim(),
      'recommendationsText': value.recommendationsText.trim(),
      'bookingAdvice': value.bookingAdvice.trim(),
      'timeZone': value.timeZone.trim(),
      'operatingWeekdays': value.operatingWeekdays
          .map((weekday) => weekday.code)
          .toList(growable: false),
      'slotDefinitions': value.slotDefinitions
          .map(
            (slot) => <String, dynamic>{
              'slotId': slot.slotId.trim(),
              'label': slot.label.trim(),
              'startMinutesLocal': slot.startMinutesLocal,
              'endMinutesLocal': slot.endMinutesLocal,
            },
          )
          .toList(growable: false),
      'pricePerSeat': value.pricePerSeat.toJson(),
      'defaultSeatsTotal': value.defaultSeatsTotal,
      'defaultMinimumConfirmedSeats': value.defaultMinimumConfirmedSeats,
      'minimumConfirmedSeatsDeadlineOffsetMinutes':
          value.minimumConfirmedSeatsDeadlineOffsetMinutes,
      'defaultReminderOffsetMinutes': value.defaultReminderOffsetMinutes,
      'meetingPointMode': value.meetingPointMode.code,
      if (value.fixedMeetingPoint != null)
        'fixedMeetingPoint': _meetingPointToJson(value.fixedMeetingPoint!),
      'isActive': value.isActive,
      'snapshotVersion': value.snapshotVersion,
      if (value.archivedAt != null)
        'archivedAt': Timestamp.fromDate(value.archivedAt!),
    };
  }

  Map<String, dynamic> _meetingPointToJson(TripPackageMeetingPoint value) {
    return <String, dynamic>{
      'label': value.label.trim(),
      if (value.location != null)
        'location': <String, dynamic>{
          'latitude': value.location!.latitude,
          'longitude': value.location!.longitude,
          'address': value.location!.address.trim(),
        },
    };
  }

  TripPackageMeetingPoint? _readMeetingPoint(Object? value) {
    final json = _asMap(value);
    final label = _readNullableString(json, 'label');
    if (label == null || label.isEmpty) {
      return null;
    }
    final locationMap = _asMap(json['location']);
    final latitude = (locationMap['latitude'] as num?)?.toDouble();
    final longitude = (locationMap['longitude'] as num?)?.toDouble();
    final address = _readNullableString(locationMap, 'address');
    final location =
        latitude != null &&
            longitude != null &&
            address != null &&
            address.isNotEmpty
        ? TripLocation(
            latitude: latitude,
            longitude: longitude,
            address: address,
          )
        : null;
    return TripPackageMeetingPoint(label: label, location: location);
  }

  TripPackageCancellation? _readCancellation(Object? value) {
    final json = _asMap(value);
    final reasonCode = _readNullableString(json, 'reasonCode');
    if (reasonCode == null || reasonCode.isEmpty) {
      return null;
    }
    return TripPackageCancellation(
      reasonCode: reasonCode,
      cancelledAt: _readDate(json['cancelledAt']),
      cancelledBy: _readNullableString(json, 'cancelledBy'),
    );
  }

  List<TripPackageSlotDefinition> _readSlotDefinitions(Object? rawValue) {
    if (rawValue is! List) {
      return const <TripPackageSlotDefinition>[];
    }
    return rawValue
        .whereType<Map>()
        .map((value) => Map<String, dynamic>.from(value))
        .map(
          (value) => TripPackageSlotDefinition(
            slotId: _readString(value, 'slotId'),
            label: _readString(value, 'label'),
            startMinutesLocal: _readInt(value, 'startMinutesLocal'),
            endMinutesLocal: _readInt(value, 'endMinutesLocal'),
          ),
        )
        .toList(growable: false);
  }

  List<TripPackageWeekday> _readWeekdays(Object? rawValue) {
    if (rawValue is! List) {
      return const <TripPackageWeekday>[];
    }
    return rawValue
        .map((value) => TripPackageWeekday.fromCode(value.toString()))
        .toList(growable: false);
  }

  String _readString(Map<String, dynamic> json, String key) {
    return (json[key] as String? ?? '').trim();
  }

  String? _readNullableString(Map<String, dynamic> json, String key) {
    final value = (json[key] as String?)?.trim();
    if (value == null || value.isEmpty) {
      return null;
    }
    return value;
  }

  int _readInt(Map<String, dynamic> json, String key, {int fallback = 0}) {
    return (json[key] as num?)?.toInt() ?? fallback;
  }

  DateTime? _readDate(Object? value) {
    if (value is Timestamp) {
      return value.toDate();
    }
    return null;
  }

  Map<String, dynamic> _asMap(Object? value) {
    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }
    return const <String, dynamic>{};
  }
}
