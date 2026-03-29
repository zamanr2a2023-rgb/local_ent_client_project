import '../firestore_validation_builder.dart';

const Set<String> kTripPackageWeekdayCodes = <String>{
  'mon',
  'tue',
  'wed',
  'thu',
  'fri',
  'sat',
  'sun',
};

const Set<String> kTripPackageMeetingPointModes = <String>{
  'fixed',
  'definedLater',
};

const Set<String> kTripPackageMeetingPointStatuses = <String>{
  'pending',
  'published',
};

const Set<String> kTripPackageDepartureStatuses = <String>{
  'scheduled',
  'cancelled',
  'completed',
};

const Set<String> kTripPackageBookingStatuses = <String>{
  'confirmed',
  'cancelled',
  'completed',
};

const Set<String> kTripPackageRefundStatuses = <String>{
  'none',
  'full',
};

const Set<String> kTripPackageBookingOperationStatuses = <String>{
  'pending',
  'succeeded',
  'failed',
};

void validateTripPackageMoney(
  FirestoreValidationBuilder builder,
  Map<String, dynamic> data,
  String key, {
  required bool requireFields,
}) {
  final money = requireFields
      ? builder.requireMap(data, key)
      : builder.optionalMap(data, key);
  if (money == null) {
    return;
  }
  if (requireFields) {
    builder.requireInt(money, 'amountMinor');
    builder.requireNonEmptyString(money, 'currency');
  } else {
    builder.optionalInt(money, 'amountMinor');
    builder.optionalNonEmptyString(money, 'currency');
  }
}

void validateTripPackageWeekdays(
  FirestoreValidationBuilder builder,
  Map<String, dynamic> data,
  String key, {
  required bool requireFields,
}) {
  final weekdays = requireFields
      ? builder.requireList(data, key)
      : builder.optionalList(data, key);
  if (weekdays == null) {
    return;
  }
  for (final weekday in weekdays) {
    if (weekday is! String || !kTripPackageWeekdayCodes.contains(weekday)) {
      final message = '$key contém weekday inválido: $weekday.';
      if (requireFields) {
        builder.critical(message);
      } else {
        builder.warn(message);
      }
    }
  }
}

void validateTripPackageSlotDefinitions(
  FirestoreValidationBuilder builder,
  Map<String, dynamic> data,
  String key, {
  required bool requireFields,
}) {
  final slots = requireFields
      ? builder.requireList(data, key)
      : builder.optionalList(data, key);
  if (slots == null) {
    return;
  }
  for (final slot in slots) {
    if (slot is! Map) {
      final message = '$key deve conter apenas mapas.';
      if (requireFields) {
        builder.critical(message);
      } else {
        builder.warn(message);
      }
      continue;
    }
    final slotMap = Map<String, dynamic>.from(slot);
    if (requireFields) {
      builder.requireNonEmptyString(slotMap, 'slotId');
      builder.requireNonEmptyString(slotMap, 'label');
      builder.requireInt(slotMap, 'startMinutesLocal');
      builder.requireInt(slotMap, 'endMinutesLocal');
    } else {
      builder.optionalNonEmptyString(slotMap, 'slotId');
      builder.optionalNonEmptyString(slotMap, 'label');
      builder.optionalInt(slotMap, 'startMinutesLocal');
      builder.optionalInt(slotMap, 'endMinutesLocal');
    }
    final startMinutes = slotMap['startMinutesLocal'];
    final endMinutes = slotMap['endMinutesLocal'];
    if (startMinutes is int &&
        endMinutes is int &&
        (startMinutes < 0 ||
            startMinutes > 1439 ||
            endMinutes < 0 ||
            endMinutes > 1439 ||
            endMinutes <= startMinutes)) {
      final message = 'slotDefinitions contém intervalo horário inválido.';
      if (requireFields) {
        builder.critical(message);
      } else {
        builder.warn(message);
      }
    }
  }
}

void validateTripPackageMeetingPoint(
  FirestoreValidationBuilder builder,
  Map<String, dynamic> data,
  String key, {
  required bool requireFields,
}) {
  final meetingPoint = requireFields
      ? builder.requireMap(data, key)
      : builder.optionalMap(data, key);
  if (meetingPoint == null) {
    return;
  }
  if (requireFields) {
    builder.requireNonEmptyString(meetingPoint, 'label');
  } else {
    builder.optionalNonEmptyString(meetingPoint, 'label');
  }
  final location = requireFields
      ? builder.optionalMap(meetingPoint, 'location')
      : builder.optionalMap(meetingPoint, 'location');
  if (location == null) {
    return;
  }
  if (requireFields) {
    builder.optionalNum(location, 'latitude');
    builder.optionalNum(location, 'longitude');
    builder.optionalNonEmptyString(location, 'address');
  } else {
    builder.optionalNum(location, 'latitude');
    builder.optionalNum(location, 'longitude');
    builder.optionalNonEmptyString(location, 'address');
  }
}

void validateTripPackageCancellation(
  FirestoreValidationBuilder builder,
  Map<String, dynamic> data,
  String key, {
  required bool requireFields,
}) {
  final cancellation = requireFields
      ? builder.requireMap(data, key)
      : builder.optionalMap(data, key);
  if (cancellation == null) {
    return;
  }
  if (requireFields) {
    builder.requireNonEmptyString(cancellation, 'reasonCode');
    builder.requireTimestamp(cancellation, 'cancelledAt');
  } else {
    builder.optionalNonEmptyString(cancellation, 'reasonCode');
    builder.optionalTimestamp(cancellation, 'cancelledAt');
  }
  builder.optionalNonEmptyString(cancellation, 'cancelledBy');
}

void validateTripPackageTemplateSnapshot(
  FirestoreValidationBuilder builder,
  Map<String, dynamic> data,
  String key, {
  required bool requireFields,
}) {
  final snapshot = requireFields
      ? builder.requireMap(data, key)
      : builder.optionalMap(data, key);
  if (snapshot == null) {
    return;
  }
  if (requireFields) {
    builder.requireNonEmptyString(snapshot, 'packageId');
    builder.requireInt(snapshot, 'snapshotVersion');
    builder.requireNonEmptyString(snapshot, 'name');
    builder.requireNonEmptyString(snapshot, 'photoUrl');
    builder.requireNonEmptyString(snapshot, 'destinationLabel');
    builder.requireNonEmptyString(snapshot, 'description');
    builder.requireNonEmptyString(snapshot, 'experience');
    builder.requireNonEmptyString(snapshot, 'activities');
    builder.requireNonEmptyString(snapshot, 'includesText');
    builder.requireNonEmptyString(snapshot, 'excludesText');
    builder.requireNonEmptyString(snapshot, 'recommendationsText');
    builder.requireNonEmptyString(snapshot, 'bookingAdvice');
    builder.requireNonEmptyString(snapshot, 'timeZone');
    builder.requireInt(snapshot, 'defaultSeatsTotal');
    builder.requireInt(snapshot, 'defaultMinimumConfirmedSeats');
    builder.requireInt(snapshot, 'minimumConfirmedSeatsDeadlineOffsetMinutes');
    builder.requireInt(snapshot, 'defaultReminderOffsetMinutes');
    builder.requireNonEmptyString(snapshot, 'meetingPointMode');
  } else {
    builder.optionalNonEmptyString(snapshot, 'packageId');
    builder.optionalInt(snapshot, 'snapshotVersion');
    builder.optionalNonEmptyString(snapshot, 'name');
    builder.optionalNonEmptyString(snapshot, 'photoUrl');
    builder.optionalNonEmptyString(snapshot, 'destinationLabel');
    builder.optionalNonEmptyString(snapshot, 'description');
    builder.optionalNonEmptyString(snapshot, 'experience');
    builder.optionalNonEmptyString(snapshot, 'activities');
    builder.optionalNonEmptyString(snapshot, 'includesText');
    builder.optionalNonEmptyString(snapshot, 'excludesText');
    builder.optionalNonEmptyString(snapshot, 'recommendationsText');
    builder.optionalNonEmptyString(snapshot, 'bookingAdvice');
    builder.optionalNonEmptyString(snapshot, 'timeZone');
    builder.optionalInt(snapshot, 'defaultSeatsTotal');
    builder.optionalInt(snapshot, 'defaultMinimumConfirmedSeats');
    builder.optionalInt(snapshot, 'minimumConfirmedSeatsDeadlineOffsetMinutes');
    builder.optionalInt(snapshot, 'defaultReminderOffsetMinutes');
    builder.optionalNonEmptyString(snapshot, 'meetingPointMode');
  }
  validateTripPackageMoney(
    builder,
    snapshot,
    'pricePerSeat',
    requireFields: requireFields,
  );
  validateTripPackageWeekdays(
    builder,
    snapshot,
    'operatingWeekdays',
    requireFields: requireFields,
  );
  validateTripPackageSlotDefinitions(
    builder,
    snapshot,
    'slotDefinitions',
    requireFields: requireFields,
  );
  validateTripPackageMeetingPoint(
    builder,
    snapshot,
    'fixedMeetingPoint',
    requireFields: false,
  );
}

void validateTripPackageDepartureSnapshot(
  FirestoreValidationBuilder builder,
  Map<String, dynamic> data,
  String key, {
  required bool requireFields,
}) {
  final snapshot = requireFields
      ? builder.requireMap(data, key)
      : builder.optionalMap(data, key);
  if (snapshot == null) {
    return;
  }
  if (requireFields) {
    builder.requireNonEmptyString(snapshot, 'departureId');
    builder.requireNonEmptyString(snapshot, 'timeZone');
    builder.requireNonEmptyString(snapshot, 'localDayKey');
    builder.requireNonEmptyString(snapshot, 'slotId');
    builder.requireNonEmptyString(snapshot, 'slotLabel');
    builder.requireTimestamp(snapshot, 'startsAt');
    builder.requireTimestamp(snapshot, 'endsAt');
    builder.requireTimestamp(snapshot, 'bookingClosesAt');
    builder.requireTimestamp(snapshot, 'minimumConfirmedSeatsDeadlineAt');
    builder.requireTimestamp(snapshot, 'reminderAt');
    builder.requireInt(snapshot, 'seatsTotal');
    builder.requireInt(snapshot, 'minimumConfirmedSeats');
    builder.requireNonEmptyString(snapshot, 'meetingPointStatus');
  } else {
    builder.optionalNonEmptyString(snapshot, 'departureId');
    builder.optionalNonEmptyString(snapshot, 'timeZone');
    builder.optionalNonEmptyString(snapshot, 'localDayKey');
    builder.optionalNonEmptyString(snapshot, 'slotId');
    builder.optionalNonEmptyString(snapshot, 'slotLabel');
    builder.optionalTimestamp(snapshot, 'startsAt');
    builder.optionalTimestamp(snapshot, 'endsAt');
    builder.optionalTimestamp(snapshot, 'bookingClosesAt');
    builder.optionalTimestamp(snapshot, 'minimumConfirmedSeatsDeadlineAt');
    builder.optionalTimestamp(snapshot, 'reminderAt');
    builder.optionalInt(snapshot, 'seatsTotal');
    builder.optionalInt(snapshot, 'minimumConfirmedSeats');
    builder.optionalNonEmptyString(snapshot, 'meetingPointStatus');
  }
  validateTripPackageMeetingPoint(
    builder,
    snapshot,
    'meetingPoint',
    requireFields: false,
  );
  validateTripPackageCancellation(
    builder,
    snapshot,
    'cancellation',
    requireFields: false,
  );
}
