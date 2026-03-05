import '../firestore_collection_validator.dart';
import '../firestore_validation_builder.dart';
import '../firestore_validation_result.dart';
import '../firestore_write_action.dart';

class SupportConfigValidator implements FirestoreCollectionValidator {
  @override
  String get collectionKey => 'config';

  static const String _supportConfigPathSuffix = 'config/support';

  bool _supportsPath(String path) {
    return path.endsWith(_supportConfigPathSuffix);
  }

  @override
  FirestoreValidationResult validateRead(
    String path,
    Map<String, dynamic> data,
  ) {
    if (!_supportsPath(path)) {
      return FirestoreValidationResult.valid();
    }
    final builder = FirestoreValidationBuilder(
      path: path,
      collectionKey: collectionKey,
      mode: FirestoreValidationMode.read,
    );
    builder.optionalNonEmptyString(data, 'supportPhone');
    if (data['supportPhone'] == null) {
      builder.warn('supportPhone em falta.');
    }
    builder.optionalTimestamp(data, 'updatedAt');
    builder.optionalNonEmptyString(data, 'updatedBy');
    builder.optionalInt(data, 'version');
    return builder.build();
  }

  @override
  FirestoreValidationResult validateWrite(
    String path,
    Map<String, dynamic> data,
    FirestoreWriteAction action,
  ) {
    if (!_supportsPath(path)) {
      return FirestoreValidationResult.valid();
    }
    final builder = FirestoreValidationBuilder(
      path: path,
      collectionKey: collectionKey,
      mode: FirestoreValidationMode.write,
    );
    if (action == FirestoreWriteAction.create) {
      builder.requireNonEmptyString(data, 'supportPhone');
      builder.requireTimestamp(data, 'updatedAt');
      builder.requireNonEmptyString(data, 'updatedBy');
    }
    builder.optionalNonEmptyString(data, 'supportPhone');
    builder.optionalTimestamp(data, 'updatedAt');
    builder.optionalNonEmptyString(data, 'updatedBy');
    builder.optionalInt(data, 'version');
    return builder.build();
  }
}
