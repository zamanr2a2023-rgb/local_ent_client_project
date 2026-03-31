import '../firestore_collection_validator.dart';
import '../firestore_validation_builder.dart';
import '../firestore_validation_result.dart';
import '../firestore_write_action.dart';
import 'trip_package_validation_helpers.dart';

class TripPackageBookingOperationValidator
    implements FirestoreCollectionValidator {
  @override
  String get collectionKey => 'tripPackageBookingOperations';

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
      builder.requireNonEmptyString(data, 'clientId');
      builder.requireNonEmptyString(data, 'idempotencyKey');
      builder.requireNonEmptyString(data, 'requestHash');
      builder.requireNonEmptyString(data, 'status');
      builder.requireTimestamp(data, 'createdAt');
      builder.requireTimestamp(data, 'updatedAt');
    } else {
      builder.optionalNonEmptyString(data, 'clientId');
      builder.optionalNonEmptyString(data, 'idempotencyKey');
      builder.optionalNonEmptyString(data, 'requestHash');
      builder.optionalNonEmptyString(data, 'status');
      builder.optionalTimestamp(data, 'createdAt');
      builder.optionalTimestamp(data, 'updatedAt');
    }

    builder.optionalNonEmptyString(data, 'bookingId');
    builder.optionalNonEmptyString(data, 'errorCode');

    final status = data['status'];
    if (status is String &&
        !kTripPackageBookingOperationStatuses.contains(status)) {
      _reportIssue(builder, 'status inválido: $status.', requireFields);
    }

    if (status == 'succeeded' && data['bookingId'] == null) {
      _reportIssue(
        builder,
        'bookingId é obrigatório quando status=succeeded.',
        requireFields,
      );
    }

    if (status == 'failed' && data['errorCode'] == null) {
      _reportIssue(
        builder,
        'errorCode é obrigatório quando status=failed.',
        requireFields,
      );
    }
  }

  void _reportIssue(
    FirestoreValidationBuilder builder,
    String message,
    bool requireFields,
  ) {
    if (requireFields) {
      builder.critical(message);
      return;
    }
    builder.warn(message);
  }
}
