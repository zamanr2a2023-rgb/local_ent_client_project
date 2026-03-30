import '../firestore_collection_validator.dart';
import '../firestore_validation_builder.dart';
import '../firestore_validation_result.dart';
import '../firestore_write_action.dart';
import 'trip_package_validation_helpers.dart';

class TripPackageDepartureValidator implements FirestoreCollectionValidator {
  @override
  String get collectionKey => 'tripPackageDepartures';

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
      builder.requireNonEmptyString(data, 'packageId');
      builder.requireInt(data, 'templateSnapshotVersion');
      builder.requireNonEmptyString(data, 'timeZone');
      builder.requireNonEmptyString(data, 'localDayKey');
      builder.requireNonEmptyString(data, 'slotId');
      builder.requireNonEmptyString(data, 'slotLabel');
      builder.requireTimestamp(data, 'startsAt');
      builder.requireTimestamp(data, 'endsAt');
      builder.requireTimestamp(data, 'bookingClosesAt');
      builder.requireTimestamp(data, 'minimumConfirmedSeatsDeadlineAt');
      builder.requireTimestamp(data, 'reminderAt');
      builder.requireNonEmptyString(data, 'status');
      builder.requireInt(data, 'seatsTotal');
      builder.requireInt(data, 'seatsBooked');
      builder.requireInt(data, 'seatsRemaining');
      builder.requireInt(data, 'minimumConfirmedSeats');
      builder.requireNonEmptyString(data, 'meetingPointStatus');
      builder.requireTimestamp(data, 'createdAt');
      builder.requireTimestamp(data, 'updatedAt');
    } else {
      builder.optionalNonEmptyString(data, 'packageId');
      builder.optionalInt(data, 'templateSnapshotVersion');
      builder.optionalNonEmptyString(data, 'timeZone');
      builder.optionalNonEmptyString(data, 'localDayKey');
      builder.optionalNonEmptyString(data, 'slotId');
      builder.optionalNonEmptyString(data, 'slotLabel');
      builder.optionalTimestamp(data, 'startsAt');
      builder.optionalTimestamp(data, 'endsAt');
      builder.optionalTimestamp(data, 'bookingClosesAt');
      builder.optionalTimestamp(data, 'minimumConfirmedSeatsDeadlineAt');
      builder.optionalTimestamp(data, 'reminderAt');
      builder.optionalNonEmptyString(data, 'status');
      builder.optionalInt(data, 'seatsTotal');
      builder.optionalInt(data, 'seatsBooked');
      builder.optionalInt(data, 'seatsRemaining');
      builder.optionalInt(data, 'minimumConfirmedSeats');
      builder.optionalNonEmptyString(data, 'meetingPointStatus');
      builder.optionalTimestamp(data, 'createdAt');
      builder.optionalTimestamp(data, 'updatedAt');
    }

    builder.optionalNonEmptyString(data, 'serviceRunId');
    builder.optionalTimestamp(data, 'reminderSentAt');
    builder.optionalTimestamp(data, 'minimumEvaluationProcessedAt');
    builder.optionalTimestamp(data, 'cancellationProcessedAt');
    builder.optionalTimestamp(data, 'completedAt');

    validateTripPackageTemplateSnapshot(
      builder,
      data,
      'templateSnapshot',
      requireFields: requireFields,
    );
    validateTripPackageMeetingPoint(
      builder,
      data,
      'meetingPoint',
      requireFields: false,
    );
    validateTripPackageCancellation(
      builder,
      data,
      'cancellation',
      requireFields: false,
    );

    final status = data['status'];
    if (status is String && !kTripPackageDepartureStatuses.contains(status)) {
      _reportIssue(
        builder,
        'status inválido: $status.',
        isCritical: requireFields,
      );
    }

    final meetingPointStatus = data['meetingPointStatus'];
    if (meetingPointStatus is String &&
        !kTripPackageMeetingPointStatuses.contains(meetingPointStatus)) {
      _reportIssue(
        builder,
        'meetingPointStatus inválido: $meetingPointStatus.',
        isCritical: requireFields,
      );
    }

    final seatsTotal = data['seatsTotal'];
    final seatsBooked = data['seatsBooked'];
    final seatsRemaining = data['seatsRemaining'];
    if (seatsTotal is int &&
        seatsBooked is int &&
        seatsRemaining is int &&
        seatsBooked + seatsRemaining != seatsTotal) {
      _reportIssue(
        builder,
        'seatsBooked + seatsRemaining deve ser igual a seatsTotal.',
        isCritical: requireFields,
      );
    }

    if (meetingPointStatus == 'published' && data['meetingPoint'] == null) {
      _reportIssue(
        builder,
        'meetingPoint é obrigatório quando meetingPointStatus=published.',
        isCritical: requireFields,
      );
    }

    if (status == 'cancelled' && data['cancellation'] == null) {
      _reportIssue(
        builder,
        'cancellation é obrigatório quando status=cancelled.',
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
