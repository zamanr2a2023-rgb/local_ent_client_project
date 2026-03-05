import '../firestore_collection_validator.dart';
import '../firestore_validation_builder.dart';
import '../firestore_validation_result.dart';
import '../firestore_write_action.dart';

class UserValidator implements FirestoreCollectionValidator {
  @override
  String get collectionKey => 'users';

  static const _allowedRoles = <String>{'client', 'driver', 'manager', 'admin'};
  static const _allowedUiCurrencies = <String>{'CVE', 'EUR', 'USD'};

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
    builder.requireString(data, 'role');
    builder.requireString(data, 'name');
    builder.requireString(data, 'phone');
    builder.requireBool(data, 'isActive');
    builder.requireTimestamp(data, 'createdAt');
    builder.requireTimestamp(data, 'updatedAt');
    _validateRole(builder, data, isWrite: true);
    builder.optionalString(data, 'name');
    builder.optionalString(data, 'phone');
    builder.optionalString(data, 'email');
    builder.optionalString(data, 'photoUrl');
    builder.optionalBool(data, 'isActive');
    builder.optionalNum(data, 'discountPercentGlobal');
    builder.optionalNum(data, 'discountPercentByTime');
    builder.optionalNum(data, 'discountPercentByDistance');
    _validateMoney(builder, data, 'discountFixed');
    builder.optionalNonEmptyString(data, 'uiCurrency');
    _validateUiCurrency(builder, data);
    builder.optionalTimestamp(data, 'createdAt');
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
      builder.requireString(data, 'role');
      builder.requireString(data, 'name');
      builder.requireString(data, 'phone');
      builder.requireBool(data, 'isActive');
      builder.requireTimestamp(data, 'createdAt');
      builder.requireTimestamp(data, 'updatedAt');
    }
    _validateRole(builder, data, isWrite: true);
    builder.optionalString(data, 'name');
    builder.optionalString(data, 'phone');
    builder.optionalString(data, 'email');
    builder.optionalString(data, 'photoUrl');
    builder.optionalBool(data, 'isActive');
    builder.optionalNum(data, 'discountPercentGlobal');
    builder.optionalNum(data, 'discountPercentByTime');
    builder.optionalNum(data, 'discountPercentByDistance');
    _validateMoney(builder, data, 'discountFixed');
    builder.optionalNonEmptyString(data, 'uiCurrency');
    _validateUiCurrency(builder, data);
    builder.optionalTimestamp(data, 'createdAt');
    builder.optionalTimestamp(data, 'updatedAt');
    return builder.build();
  }

  void _validateMoney(
    FirestoreValidationBuilder builder,
    Map<String, dynamic> data,
    String key,
  ) {
    final money = builder.optionalMap(data, key);
    if (money == null) {
      return;
    }
    builder.optionalInt(money, 'amountMinor');
    builder.optionalNonEmptyString(money, 'currency');
  }

  void _validateRole(
    FirestoreValidationBuilder builder,
    Map<String, dynamic> data, {
    required bool isWrite,
  }) {
    final role = data['role'];
    if (role == null) {
      if (isWrite) {
        builder.critical('role em falta.');
      }
      return;
    }
    if (role is! String) {
      if (isWrite) {
        builder.critical('role deve ser string.');
      } else {
        builder.warn('role deve ser string.');
      }
      return;
    }
    if (!_allowedRoles.contains(role)) {
      if (isWrite) {
        builder.critical('role inválido: $role.');
      } else {
        builder.warn('role inválido: $role.');
      }
    }
  }

  void _validateUiCurrency(
    FirestoreValidationBuilder builder,
    Map<String, dynamic> data,
  ) {
    final uiCurrency = data['uiCurrency'];
    if (uiCurrency == null) {
      return;
    }
    if (uiCurrency is! String) {
      builder.critical('uiCurrency deve ser string.');
      return;
    }
    final normalized = uiCurrency.trim().toUpperCase();
    if (!_allowedUiCurrencies.contains(normalized)) {
      builder.critical('uiCurrency inválida: $uiCurrency.');
    }
  }
}
