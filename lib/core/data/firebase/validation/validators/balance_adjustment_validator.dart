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
    _validateMoney(builder, data, 'delta', requireFields: true);
    builder.requireString(data, 'reason');
    builder.requireTimestamp(data, 'createdAt');
    builder.optionalString(data, 'tripId');
    builder.optionalInt(data, 'cycleIndex');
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
      _validateMoney(builder, data, 'delta', requireFields: true);
      builder.requireString(data, 'reason');
      builder.requireTimestamp(data, 'createdAt');
    }
    builder.optionalString(data, 'clientId');
    builder.optionalString(data, 'adminId');
    _validateMoney(builder, data, 'delta');
    builder.optionalString(data, 'reason');
    builder.optionalString(data, 'tripId');
    builder.optionalInt(data, 'cycleIndex');
    builder.optionalTimestamp(data, 'createdAt');
    return builder.build();
  }

  void _validateMoney(
    FirestoreValidationBuilder builder,
    Map<String, dynamic> data,
    String key, {
    bool requireFields = false,
  }) {
    final money = requireFields
        ? builder.requireMap(data, key)
        : builder.optionalMap(data, key);
    if (money == null) {
      return;
    }
    if (requireFields) {
      builder.requireInt(money, 'amountMinor');
      builder.requireNonEmptyString(money, 'currency');
      return;
    }
    builder.optionalInt(money, 'amountMinor');
    builder.optionalNonEmptyString(money, 'currency');
  }
}
