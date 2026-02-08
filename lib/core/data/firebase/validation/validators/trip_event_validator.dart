import '../firestore_collection_validator.dart';
import '../firestore_validation_builder.dart';
import '../firestore_validation_result.dart';
import '../firestore_write_action.dart';

class TripEventValidator implements FirestoreCollectionValidator {
  @override
  String get collectionKey => 'tripEvents/events';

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
    builder.requireString(data, 'fromState');
    builder.requireString(data, 'toState');
    builder.requireString(data, 'actorId');
    builder.requireString(data, 'eventType');
    builder.requireTimestamp(data, 'createdAt');
    builder.optionalMap(data, 'metadata');
    builder.optionalTimestamp(data, 'tripEventExpiresAt');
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
      builder.requireString(data, 'fromState');
      builder.requireString(data, 'toState');
      builder.requireString(data, 'actorId');
      builder.requireString(data, 'eventType');
      builder.requireTimestamp(data, 'createdAt');
      builder.requireTimestamp(data, 'tripEventExpiresAt');
    }
    builder.optionalString(data, 'fromState');
    builder.optionalString(data, 'toState');
    builder.optionalString(data, 'actorId');
    builder.optionalString(data, 'eventType');
    builder.optionalMap(data, 'metadata');
    builder.optionalTimestamp(data, 'createdAt');
    builder.optionalTimestamp(data, 'tripEventExpiresAt');
    return builder.build();
  }
}
