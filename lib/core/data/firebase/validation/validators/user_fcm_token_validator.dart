import '../firestore_collection_validator.dart';
import '../firestore_validation_builder.dart';
import '../firestore_validation_result.dart';
import '../firestore_write_action.dart';

class UserFcmTokenValidator implements FirestoreCollectionValidator {
  @override
  String get collectionKey => 'users/fcmTokens';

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
    builder.optionalString(data, 'token');
    builder.optionalString(data, 'platform');
    builder.optionalString(data, 'appVersion');
    builder.optionalBool(data, 'enabled');
    builder.optionalTimestamp(data, 'createdAt');
    builder.optionalTimestamp(data, 'updatedAt');
    builder.optionalTimestamp(data, 'lastSeenAt');
    builder.optionalTimestamp(data, 'tokenExpiresAt');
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
      builder.requireString(data, 'token');
      builder.requireString(data, 'platform');
      builder.requireBool(data, 'enabled');
      builder.requireTimestamp(data, 'createdAt');
      builder.requireTimestamp(data, 'updatedAt');
      builder.requireTimestamp(data, 'lastSeenAt');
      builder.requireTimestamp(data, 'tokenExpiresAt');
    }
    builder.optionalString(data, 'token');
    builder.optionalString(data, 'platform');
    builder.optionalString(data, 'appVersion');
    builder.optionalBool(data, 'enabled');
    builder.optionalTimestamp(data, 'createdAt');
    builder.optionalTimestamp(data, 'updatedAt');
    builder.optionalTimestamp(data, 'lastSeenAt');
    builder.optionalTimestamp(data, 'tokenExpiresAt');
    return builder.build();
  }
}
