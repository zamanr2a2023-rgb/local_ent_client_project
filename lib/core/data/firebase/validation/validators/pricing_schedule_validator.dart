import '../firestore_collection_validator.dart';
import '../firestore_validation_builder.dart';
import '../firestore_validation_result.dart';
import '../firestore_write_action.dart';

class PricingScheduleValidator implements FirestoreCollectionValidator {
  @override
  String get collectionKey => 'pricingSchedules';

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
    builder.requireTimestamp(data, 'dateFrom');
    builder.requireTimestamp(data, 'dateTo');
    builder.requireInt(data, 'hourStart');
    builder.requireInt(data, 'hourEnd');
    builder.requireNum(data, 'coefficient');
    builder.requireString(data, 'label');
    builder.requireBool(data, 'isActive');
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
      builder.requireTimestamp(data, 'dateFrom');
      builder.requireTimestamp(data, 'dateTo');
      builder.requireInt(data, 'hourStart');
      builder.requireInt(data, 'hourEnd');
      builder.requireNum(data, 'coefficient');
      builder.requireString(data, 'label');
      builder.requireBool(data, 'isActive');
    }
    builder.optionalTimestamp(data, 'dateFrom');
    builder.optionalTimestamp(data, 'dateTo');
    builder.optionalInt(data, 'hourStart');
    builder.optionalInt(data, 'hourEnd');
    builder.optionalNum(data, 'coefficient');
    builder.optionalString(data, 'label');
    builder.optionalBool(data, 'isActive');
    return builder.build();
  }
}
