import '../firestore_collection_validator.dart';
import '../firestore_validation_builder.dart';
import '../firestore_validation_result.dart';
import '../firestore_write_action.dart';

class BalanceValidator implements FirestoreCollectionValidator {
  @override
  String get collectionKey => 'balances';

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
    builder.requireInt(data, 'balanceCents');
    builder.requireInt(data, 'debtLimitCents');
    builder.requireTimestamp(data, 'createdAt');
    builder.requireTimestamp(data, 'updatedAt');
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
      builder.requireInt(data, 'balanceCents', allowFieldValue: true);
      builder.requireInt(data, 'debtLimitCents', allowFieldValue: true);
      builder.requireTimestamp(data, 'createdAt');
      builder.requireTimestamp(data, 'updatedAt');
    }
    builder.optionalInt(data, 'balanceCents', allowFieldValue: true);
    builder.optionalInt(data, 'debtLimitCents', allowFieldValue: true);
    builder.optionalTimestamp(data, 'createdAt');
    builder.optionalTimestamp(data, 'updatedAt');
    return builder.build();
  }
}
