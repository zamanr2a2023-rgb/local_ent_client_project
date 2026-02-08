import '../firestore_collection_validator.dart';
import '../firestore_validation_builder.dart';
import '../firestore_validation_result.dart';
import '../firestore_write_action.dart';

class BalanceAdjustmentValidator implements FirestoreCollectionValidator {
  @override
  String get collectionKey => 'balance_adjustments';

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
    builder.requireString(data, 'clientId');
    builder.requireString(data, 'adminId');
    builder.requireInt(data, 'deltaCents');
    builder.requireString(data, 'reason');
    builder.requireTimestamp(data, 'createdAt');
    builder.optionalString(data, 'tripId');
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
      builder.requireString(data, 'clientId');
      builder.requireString(data, 'adminId');
      builder.requireInt(data, 'deltaCents');
      builder.requireString(data, 'reason');
      builder.requireTimestamp(data, 'createdAt');
    }
    builder.optionalString(data, 'clientId');
    builder.optionalString(data, 'adminId');
    builder.optionalInt(data, 'deltaCents');
    builder.optionalString(data, 'reason');
    builder.optionalString(data, 'tripId');
    builder.optionalTimestamp(data, 'createdAt');
    return builder.build();
  }
}
