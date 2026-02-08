import '../firestore_collection_validator.dart';
import '../firestore_validation_builder.dart';
import '../firestore_validation_result.dart';
import '../firestore_write_action.dart';

class SpecialDayValidator implements FirestoreCollectionValidator {
  @override
  String get collectionKey => 'specialDays';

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
    builder.requireTimestamp(data, 'date');
    builder.requireNum(data, 'coefficientOverride');
    builder.requireString(data, 'label');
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
      builder.requireTimestamp(data, 'date');
      builder.requireNum(data, 'coefficientOverride');
      builder.requireString(data, 'label');
    }
    builder.optionalTimestamp(data, 'date');
    builder.optionalNum(data, 'coefficientOverride');
    builder.optionalString(data, 'label');
    return builder.build();
  }
}
