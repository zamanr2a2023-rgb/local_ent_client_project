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
      builder.requireNonEmptyString(data, 'requestHash');
      builder.requireNonEmptyString(data, 'status');
      builder.requireNonEmptyString(data, 'bookingId');
      builder.requireTimestamp(data, 'createdAt');
      builder.requireTimestamp(data, 'updatedAt');
    } else {
      builder.optionalNonEmptyString(data, 'clientId');
      builder.optionalNonEmptyString(data, 'requestHash');
      builder.optionalNonEmptyString(data, 'status');
      builder.optionalNonEmptyString(data, 'bookingId');
      builder.optionalTimestamp(data, 'createdAt');
      builder.optionalTimestamp(data, 'updatedAt');
    }
    builder.optionalNonEmptyString(data, 'errorCode');

    final status = data['status'];
    if (status is String &&
        !kTripPackageBookingOperationStatuses.contains(status)) {
      if (requireFields) {
        builder.critical('status inválido: $status.');
      } else {
        builder.warn('status inválido: $status.');
      }
    }

    if (status == 'failed' && data['errorCode'] == null) {
      if (requireFields) {
        builder.critical('errorCode é obrigatório quando status=failed.');
      } else {
        builder.warn('errorCode é obrigatório quando status=failed.');
      }
    }
  }
}
