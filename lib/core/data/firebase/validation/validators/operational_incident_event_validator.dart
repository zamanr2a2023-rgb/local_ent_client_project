import '../firestore_collection_validator.dart';
import '../firestore_validation_builder.dart';
import '../firestore_validation_result.dart';
import '../firestore_write_action.dart';

class OperationalIncidentEventValidator
    implements FirestoreCollectionValidator {
  @override
  String get collectionKey => 'operationalIncidents/events';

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
    builder.requireNonEmptyString(data, 'action');
    builder.requireNonEmptyString(data, 'actorId');
    builder.requireNonEmptyString(data, 'actorRole');
    builder.requireTimestamp(data, 'createdAt');
    builder.optionalNonEmptyString(data, 'note');
    builder.optionalMap(data, 'metadata');
    builder.optionalTimestamp(data, 'retentionExpiresAt');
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
      builder.requireNonEmptyString(data, 'action');
      builder.requireNonEmptyString(data, 'actorId');
      builder.requireNonEmptyString(data, 'actorRole');
      builder.requireTimestamp(data, 'createdAt');
      builder.requireTimestamp(data, 'retentionExpiresAt');
    }
    builder.optionalString(data, 'action', allowFieldValue: true);
    builder.optionalString(data, 'actorId', allowFieldValue: true);
    builder.optionalString(data, 'actorRole', allowFieldValue: true);
    builder.optionalString(data, 'note', allowFieldValue: true);
    builder.optionalMap(data, 'metadata');
    builder.optionalTimestamp(data, 'createdAt');
    builder.optionalTimestamp(data, 'retentionExpiresAt');
    return builder.build();
  }
}
