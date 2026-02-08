import '../firestore_collection_validator.dart';
import '../firestore_validation_builder.dart';
import '../firestore_validation_result.dart';
import '../firestore_write_action.dart';

class TripPathPointValidator implements FirestoreCollectionValidator {
  @override
  String get collectionKey => 'trips/pathPoints';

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
    builder.requireNum(data, 'latitude');
    builder.requireNum(data, 'longitude');
    builder.requireTimestamp(data, 'timestamp');
    builder.optionalTimestamp(data, 'pathPointExpiresAt');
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
      builder.requireNum(data, 'latitude');
      builder.requireNum(data, 'longitude');
      builder.requireTimestamp(data, 'timestamp');
      builder.requireTimestamp(data, 'pathPointExpiresAt');
    }
    builder.optionalNum(data, 'latitude');
    builder.optionalNum(data, 'longitude');
    builder.optionalTimestamp(data, 'timestamp');
    builder.optionalTimestamp(data, 'pathPointExpiresAt');
    return builder.build();
  }
}
