import '../firestore_collection_validator.dart';
import '../firestore_validation_builder.dart';
import '../firestore_validation_result.dart';
import '../firestore_write_action.dart';

class SupportRequestValidator implements FirestoreCollectionValidator {
  @override
  String get collectionKey => 'supportRequests';

  static const Set<String> _allowedStatus = <String>{'open', 'resolved'};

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
    builder.optionalNonEmptyString(data, 'userId');
    builder.optionalNonEmptyString(data, 'role');
    builder.optionalNonEmptyString(data, 'displayName');
    builder.optionalNonEmptyString(data, 'email');
    builder.optionalNonEmptyString(data, 'type');
    builder.optionalNonEmptyString(data, 'sourceType');
    builder.optionalNonEmptyString(data, 'subject');
    builder.optionalNonEmptyString(data, 'message');
    builder.optionalNonEmptyString(data, 'tripId');
    builder.optionalNonEmptyString(data, 'chatThreadId');
    builder.optionalNonEmptyString(data, 'status');
    builder.optionalTimestamp(data, 'requestedAt');
    builder.optionalNonEmptyString(data, 'requestedBy');
    builder.optionalTimestamp(data, 'resolvedAt');
    builder.optionalNonEmptyString(data, 'resolvedBy');
    builder.optionalTimestamp(data, 'updatedAt');
    if (data['status'] == null) {
      builder.warn('status em falta em supportRequests.');
    }
    if (data['requestedAt'] == null) {
      builder.warn('requestedAt em falta em supportRequests.');
    }
    _validateStatus(builder, data, isWrite: false);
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
    if (action == FirestoreWriteAction.create) {
      builder.requireNonEmptyString(data, 'status');
      builder.requireTimestamp(data, 'requestedAt');
      builder.requireNonEmptyString(data, 'requestedBy');
      builder.requireTimestamp(data, 'updatedAt');
    }
    builder.optionalNonEmptyString(data, 'userId');
    builder.optionalNonEmptyString(data, 'role');
    builder.optionalNonEmptyString(data, 'displayName');
    builder.optionalNonEmptyString(data, 'email');
    builder.optionalNonEmptyString(data, 'type');
    builder.optionalNonEmptyString(data, 'sourceType');
    builder.optionalNonEmptyString(data, 'subject');
    builder.optionalNonEmptyString(data, 'message');
    builder.optionalNonEmptyString(data, 'tripId');
    builder.optionalNonEmptyString(data, 'chatThreadId');
    builder.optionalNonEmptyString(data, 'status');
    builder.optionalTimestamp(data, 'requestedAt');
    builder.optionalNonEmptyString(data, 'requestedBy');
    builder.optionalTimestamp(data, 'resolvedAt');
    builder.optionalNonEmptyString(data, 'resolvedBy');
    builder.optionalTimestamp(data, 'updatedAt');
    _validateStatus(builder, data, isWrite: true);
    return builder.build();
  }

  void _validateStatus(
    FirestoreValidationBuilder builder,
    Map<String, dynamic> data, {
    required bool isWrite,
  }) {
    final status = data['status'];
    if (status == null) {
      return;
    }
    if (status is! String) {
      if (isWrite) {
        builder.critical('status deve ser string.');
      } else {
        builder.warn('status deve ser string.');
      }
      return;
    }
    if (!_allowedStatus.contains(status.trim().toLowerCase())) {
      if (isWrite) {
        builder.critical('status inválido em supportRequests: $status.');
      } else {
        builder.warn('status inválido em supportRequests: $status.');
      }
    }
  }
}
