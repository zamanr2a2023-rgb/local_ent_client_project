import '../firestore_collection_validator.dart';
import '../firestore_validation_builder.dart';
import '../firestore_validation_result.dart';
import '../firestore_write_action.dart';
import 'trip_package_validation_helpers.dart';

class TripPackageValidator implements FirestoreCollectionValidator {
  @override
  String get collectionKey => 'tripPackages';

  @override
  FirestoreValidationResult validateRead(
    String path,
    Map<String, dynamic> data,
  ) {
    final builder = FirestoreValidationBuilder(
      path: path,
      collectionKey: collectionKey,
      mode: FirestoreValidationMode.read,
    );
    _validateCommonFields(builder, data, requireFields: true);
    return builder.build();
  }

  @override
  FirestoreValidationResult validateWrite(
    String path,
    Map<String, dynamic> data,
    FirestoreWriteAction action,
  ) {
    final builder = FirestoreValidationBuilder(
      path: path,
      collectionKey: collectionKey,
      mode: FirestoreValidationMode.write,
    );
    _validateCommonFields(
      builder,
      data,
      requireFields: action == FirestoreWriteAction.create,
    );
    return builder.build();
  }

  void _validateCommonFields(
    FirestoreValidationBuilder builder,
    Map<String, dynamic> data, {
    required bool requireFields,
  }) {
    if (requireFields) {
      builder.requireNonEmptyString(data, 'name');
      builder.requireNonEmptyString(data, 'photoUrl');
      builder.requireNonEmptyString(data, 'destinationLabel');
      builder.requireNonEmptyString(data, 'description');
      builder.requireNonEmptyString(data, 'experience');
      builder.requireNonEmptyString(data, 'activities');
      builder.requireNonEmptyString(data, 'includesText');
      builder.requireNonEmptyString(data, 'excludesText');
      builder.requireNonEmptyString(data, 'recommendationsText');
      builder.requireNonEmptyString(data, 'bookingAdvice');
      builder.requireNonEmptyString(data, 'timeZone');
      builder.requireInt(data, 'defaultSeatsTotal');
      builder.requireInt(data, 'defaultMinimumConfirmedSeats');
      builder.requireInt(data, 'minimumConfirmedSeatsDeadlineOffsetMinutes');
      builder.requireInt(data, 'defaultReminderOffsetMinutes');
      builder.requireNonEmptyString(data, 'meetingPointMode');
      builder.requireBool(data, 'isActive');
      builder.requireInt(data, 'snapshotVersion');
      builder.requireTimestamp(data, 'createdAt');
      builder.requireTimestamp(data, 'updatedAt');
    } else {
      builder.optionalNonEmptyString(data, 'name');
      builder.optionalNonEmptyString(data, 'photoUrl');
      builder.optionalNonEmptyString(data, 'destinationLabel');
      builder.optionalNonEmptyString(data, 'description');
      builder.optionalNonEmptyString(data, 'experience');
      builder.optionalNonEmptyString(data, 'activities');
      builder.optionalNonEmptyString(data, 'includesText');
      builder.optionalNonEmptyString(data, 'excludesText');
      builder.optionalNonEmptyString(data, 'recommendationsText');
      builder.optionalNonEmptyString(data, 'bookingAdvice');
      builder.optionalNonEmptyString(data, 'timeZone');
      builder.optionalInt(data, 'defaultSeatsTotal');
      builder.optionalInt(data, 'defaultMinimumConfirmedSeats');
      builder.optionalInt(data, 'minimumConfirmedSeatsDeadlineOffsetMinutes');
      builder.optionalInt(data, 'defaultReminderOffsetMinutes');
      builder.optionalNonEmptyString(data, 'meetingPointMode');
      builder.optionalBool(data, 'isActive');
      builder.optionalInt(data, 'snapshotVersion');
      builder.optionalTimestamp(data, 'createdAt');
      builder.optionalTimestamp(data, 'updatedAt');
    }

    builder.optionalTimestamp(data, 'archivedAt');
    validateTripPackageMoney(
      builder,
      data,
      'pricePerSeat',
      requireFields: requireFields,
    );
    validateTripPackageWeekdays(
      builder,
      data,
      'operatingWeekdays',
      requireFields: requireFields,
    );
    validateTripPackageSlotDefinitions(
      builder,
      data,
      'slotDefinitions',
      requireFields: requireFields,
    );
    validateTripPackageMeetingPoint(
      builder,
      data,
      'fixedMeetingPoint',
      requireFields: false,
    );

    final meetingPointMode = data['meetingPointMode'];
    if (meetingPointMode is String &&
        !kTripPackageMeetingPointModes.contains(meetingPointMode)) {
      _reportIssue(
        builder,
        'meetingPointMode inválido: $meetingPointMode.',
        isCritical: requireFields,
      );
    }

    final seatsTotal = data['defaultSeatsTotal'];
    final minimumSeats = data['defaultMinimumConfirmedSeats'];
    if (seatsTotal is int && minimumSeats is int && minimumSeats > seatsTotal) {
      _reportIssue(
        builder,
        'defaultMinimumConfirmedSeats não pode exceder defaultSeatsTotal.',
        isCritical: requireFields,
      );
    }

    final minimumCutoff = data['minimumConfirmedSeatsDeadlineOffsetMinutes'];
    final reminderOffset = data['defaultReminderOffsetMinutes'];
    if (minimumCutoff is int &&
        reminderOffset is int &&
        reminderOffset >= minimumCutoff) {
      _reportIssue(
        builder,
        'defaultReminderOffsetMinutes deve ser inferior ao cutoff mínimo.',
        isCritical: requireFields,
      );
    }

    if (meetingPointMode == 'fixed' && data['fixedMeetingPoint'] == null) {
      _reportIssue(
        builder,
        'fixedMeetingPoint é obrigatório quando meetingPointMode=fixed.',
        isCritical: requireFields,
      );
    }
  }

  void _reportIssue(
    FirestoreValidationBuilder builder,
    String message, {
    required bool isCritical,
  }) {
    if (isCritical) {
      builder.critical(message);
      return;
    }
    builder.warn(message);
  }
}
