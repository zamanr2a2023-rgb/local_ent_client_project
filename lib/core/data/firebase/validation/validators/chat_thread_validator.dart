import '../firestore_collection_validator.dart';
import '../firestore_validation_builder.dart';
import '../firestore_validation_result.dart';
import '../firestore_write_action.dart';

class ChatThreadValidator implements FirestoreCollectionValidator {
  static const Set<String> _allowedTypes = <String>{
    'support_client_ops',
    'trip_client_driver',
  };
  static const Set<String> _allowedStatuses = <String>{'open', 'closed'};
  static const Set<String> _allowedSenderRoles = <String>{
    'client',
    'driver',
    'admin',
    'manager',
    'ops',
    'system',
  };

  @override
  String get collectionKey => 'chatThreads';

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
    _validate(builder, data, requireCoreFields: false);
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
    _validate(
      builder,
      data,
      requireCoreFields: action == FirestoreWriteAction.create,
    );
    return builder.build();
  }

  void _validate(
    FirestoreValidationBuilder builder,
    Map<String, dynamic> data, {
    required bool requireCoreFields,
  }) {
    if (requireCoreFields) {
      builder.requireNonEmptyString(data, 'type');
      builder.requireNonEmptyString(data, 'status');
      builder.requireNonEmptyString(data, 'clientId');
      builder.requireTimestamp(data, 'createdAt');
      builder.requireTimestamp(data, 'updatedAt');
      builder.requireTimestamp(data, 'lastMessageAt');
      builder.requireBool(data, 'needsOpsAttention');
    }
    builder.optionalNonEmptyString(data, 'type');
    builder.optionalNonEmptyString(data, 'status');
    builder.optionalNonEmptyString(data, 'clientId');
    builder.optionalNonEmptyString(data, 'tripId');
    builder.optionalNonEmptyString(data, 'driverId');
    builder.optionalNonEmptyString(data, 'supportRequestId');
    builder.optionalTimestamp(data, 'createdAt');
    builder.optionalTimestamp(data, 'updatedAt');
    builder.optionalTimestamp(data, 'lastMessageAt');
    builder.optionalNonEmptyString(data, 'lastMessageText');
    builder.optionalNonEmptyString(data, 'lastSenderUserId');
    builder.optionalNonEmptyString(data, 'lastSenderRole');
    builder.optionalBool(data, 'needsOpsAttention');
    _validateValueInSet(
      builder,
      value: data['type'],
      key: 'type',
      allowed: _allowedTypes,
    );
    _validateValueInSet(
      builder,
      value: data['status'],
      key: 'status',
      allowed: _allowedStatuses,
    );
    _validateValueInSet(
      builder,
      value: data['lastSenderRole'],
      key: 'lastSenderRole',
      allowed: _allowedSenderRoles,
    );
  }

  void _validateValueInSet(
    FirestoreValidationBuilder builder, {
    required Object? value,
    required String key,
    required Set<String> allowed,
  }) {
    if (value == null) {
      return;
    }
    if (value is! String) {
      builder.warn('$key deve ser string.');
      return;
    }
    if (!allowed.contains(value.trim())) {
      builder.warn('$key inválido: $value.');
    }
  }
}
