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
    _validateMoney(builder, data, 'balance', requireFields: true);
    _validateMoney(builder, data, 'debtLimit', requireFields: true);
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
      _validateMoney(builder, data, 'balance', requireFields: true);
      _validateMoney(builder, data, 'debtLimit', requireFields: true);
      builder.requireTimestamp(data, 'createdAt');
      builder.requireTimestamp(data, 'updatedAt');
    }
    _validateMoney(builder, data, 'balance');
    _validateMoney(builder, data, 'debtLimit');
    builder.optionalTimestamp(data, 'createdAt');
    builder.optionalTimestamp(data, 'updatedAt');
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
