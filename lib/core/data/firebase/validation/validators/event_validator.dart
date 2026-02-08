import '../firestore_collection_validator.dart';
import '../firestore_validation_builder.dart';
import '../firestore_validation_result.dart';
import '../firestore_write_action.dart';

class EventValidator implements FirestoreCollectionValidator {
  @override
  String get collectionKey => 'events';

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
    builder.requireString(data, 'targetType');
    builder.requireString(data, 'title');
    builder.requireString(data, 'message');
    builder.requireTimestamp(data, 'scheduledAt');
    builder.requireString(data, 'createdByAdminId');
    builder.requireString(data, 'status');
    builder.requireTimestamp(data, 'createdAt');
    builder.requireTimestamp(data, 'updatedAt');
    builder.optionalString(data, 'targetId');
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
      builder.requireString(data, 'targetType');
      builder.requireString(data, 'title');
      builder.requireString(data, 'message');
      builder.requireTimestamp(data, 'scheduledAt');
      builder.requireString(data, 'createdByAdminId');
      builder.requireString(data, 'status');
      builder.requireTimestamp(data, 'createdAt');
      builder.requireTimestamp(data, 'updatedAt');
    }
    builder.optionalString(data, 'targetType');
    builder.optionalString(data, 'targetId');
    builder.optionalString(data, 'title');
    builder.optionalString(data, 'message');
    builder.optionalTimestamp(data, 'scheduledAt');
    builder.optionalString(data, 'createdByAdminId');
    builder.optionalString(data, 'status');
    builder.optionalTimestamp(data, 'createdAt');
    builder.optionalTimestamp(data, 'updatedAt');
    return builder.build();
  }
}
