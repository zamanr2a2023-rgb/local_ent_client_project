import '../firestore_collection_validator.dart';
import '../firestore_validation_builder.dart';
import '../firestore_validation_result.dart';
import '../firestore_write_action.dart';

class CancellationPolicyValidator implements FirestoreCollectionValidator {
  @override
  String get collectionKey => 'config';

  bool _supportsPath(String path) {
    return path.endsWith('config/cancellation_policy_public') ||
        path.endsWith('config/cancellation_policy_admin') ||
        path.endsWith('config/cancellation_policy') ||
        path.endsWith('config/currency');
  }

  bool _supportsCurrencyPath(String path) {
    return path.endsWith('config/currency');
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
    if (_supportsCurrencyPath(path)) {
      _validateCurrencyConfig(builder, data, isCreate: false);
      return builder.build();
    }
    _validateMoney(builder, data, 'preArrivalFee');
    _validateMoney(builder, data, 'postArrivalFee');
    _validateMoney(builder, data, 'noShowFee');
    builder.optionalInt(data, 'noShowMinutes');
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
    if (_supportsCurrencyPath(path)) {
      _validateCurrencyConfig(
        builder,
        data,
        isCreate: action == FirestoreWriteAction.create,
      );
      return builder.build();
    }
    if (action == FirestoreWriteAction.create) {
      _validateMoney(builder, data, 'preArrivalFee', requireFields: true);
      _validateMoney(builder, data, 'postArrivalFee', requireFields: true);
      _validateMoney(builder, data, 'noShowFee', requireFields: true);
      builder.requireInt(data, 'noShowMinutes');
    }
    _validateMoney(builder, data, 'preArrivalFee');
    _validateMoney(builder, data, 'postArrivalFee');
    _validateMoney(builder, data, 'noShowFee');
    builder.optionalInt(data, 'noShowMinutes');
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

  void _validateCurrencyConfig(
    FirestoreValidationBuilder builder,
    Map<String, dynamic> data, {
    required bool isCreate,
  }) {
    if (isCreate) {
      builder.requireNonEmptyString(data, 'cveToEur');
      builder.requireNonEmptyString(data, 'cveToUsd');
      builder.requireTimestamp(data, 'updatedAt');
      builder.requireNonEmptyString(data, 'updatedBy');
    }
    builder.optionalNonEmptyString(data, 'cveToEur');
    builder.optionalNonEmptyString(data, 'cveToUsd');
    builder.optionalTimestamp(data, 'updatedAt');
    builder.optionalNonEmptyString(data, 'updatedBy');
    builder.optionalInt(data, 'version');
  }
}
