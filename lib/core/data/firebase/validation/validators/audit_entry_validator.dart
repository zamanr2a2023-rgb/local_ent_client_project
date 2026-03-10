import '../firestore_collection_validator.dart';
import '../firestore_validation_builder.dart';
import '../firestore_validation_result.dart';
import '../firestore_write_action.dart';

class AuditEntryValidator implements FirestoreCollectionValidator {
  @override
  String get collectionKey => 'audit';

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
    builder.optionalString(data, 'actionType');
    builder.optionalString(data, 'adminId');
    builder.optionalString(data, 'adminName');
    builder.optionalString(data, 'adminEmail');
    builder.optionalString(data, 'reason');
    builder.optionalMap(data, 'before');
    builder.optionalMap(data, 'after');
    builder.optionalString(data, 'subject');
    builder.optionalString(data, 'subjectDisplayName');
    builder.optionalString(data, 'subjectEmail');
    builder.optionalTimestamp(data, 'createdAt');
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
      builder.requireString(data, 'actionType');
      builder.requireString(data, 'adminId');
      builder.requireString(data, 'adminName');
      builder.requireString(data, 'reason');
      builder.requireMap(data, 'before');
      builder.requireMap(data, 'after');
      builder.requireTimestamp(data, 'createdAt');
    }
    builder.optionalString(data, 'actionType');
    builder.optionalString(data, 'adminId');
    builder.optionalString(data, 'adminName');
    builder.optionalString(data, 'adminEmail');
    builder.optionalString(data, 'reason');
    builder.optionalMap(data, 'before');
    builder.optionalMap(data, 'after');
    builder.optionalString(data, 'subject');
    builder.optionalString(data, 'subjectDisplayName');
    builder.optionalString(data, 'subjectEmail');
    builder.optionalTimestamp(data, 'createdAt');
    return builder.build();
  }
}
