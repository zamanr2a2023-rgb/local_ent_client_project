import '../firestore_collection_validator.dart';
import '../firestore_validation_builder.dart';
import '../firestore_validation_result.dart';
import '../firestore_write_action.dart';

class DriversPublicValidator implements FirestoreCollectionValidator {
  @override
  String get collectionKey => 'driversPublic';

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
    builder.optionalString(data, 'initials');
    builder.optionalString(data, 'displayName');
    builder.optionalString(data, 'photoUrl');
    builder.optionalNum(data, 'rating');
    builder.optionalTimestamp(data, 'updatedAt');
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
      builder.requireString(data, 'initials');
      builder.requireString(data, 'displayName');
      builder.requireTimestamp(data, 'updatedAt');
    }
    builder.optionalString(data, 'initials');
    builder.optionalString(data, 'displayName');
    builder.optionalString(data, 'photoUrl');
    builder.optionalNum(data, 'rating');
    builder.optionalTimestamp(data, 'updatedAt');
    return builder.build();
  }
}
