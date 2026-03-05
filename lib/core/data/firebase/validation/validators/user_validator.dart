import '../firestore_collection_validator.dart';
import '../firestore_validation_builder.dart';
import '../firestore_validation_result.dart';
import '../firestore_write_action.dart';

class UserValidator implements FirestoreCollectionValidator {
  @override
  String get collectionKey => 'users';

  static const _allowedRoles = <String>{'client', 'driver', 'manager', 'admin'};
  static const _allowedUiCurrencies = <String>{'CVE', 'EUR', 'USD'};
  static const _allowedSupportPasswordHelpStatus = <String>{
    'open',
    'resolved',
  };
  static const _allowedManagerPermissionKeys = <String>{
    'vt',
    'vr',
    'va',
    'vd',
    'vc',
    'vs',
    'cs',
    'ts',
    'rp',
    'me',
    'av',
    'ed',
    'updatedAt',
    'updatedBy',
  };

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
    _validateManagerPermissions(builder, data, isWrite: false);
    _validateSupport(builder, data, isWrite: false);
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
    _validateManagerPermissions(builder, data, isWrite: true);
    _validateSupport(builder, data, isWrite: true);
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

  void _validateSupport(
    FirestoreValidationBuilder builder,
    Map<String, dynamic> data, {
    required bool isWrite,
  }) {
    final supportRaw = data['support'];
    if (supportRaw == null) {
      return;
    }
    if (supportRaw is! Map) {
      if (isWrite) {
        builder.critical('support deve ser mapa.');
      } else {
        builder.warn('support deve ser mapa.');
      }
      return;
    }
    final support = Map<String, dynamic>.from(supportRaw);
    final passwordHelpRaw = support['passwordHelp'];
    if (passwordHelpRaw == null) {
      return;
    }
    if (passwordHelpRaw is! Map) {
      if (isWrite) {
        builder.critical('support.passwordHelp deve ser mapa.');
      } else {
        builder.warn('support.passwordHelp deve ser mapa.');
      }
      return;
    }
    final passwordHelp = Map<String, dynamic>.from(passwordHelpRaw);
    builder.optionalNonEmptyString(passwordHelp, 'status');
    builder.optionalTimestamp(passwordHelp, 'requestedAt');
    builder.optionalNonEmptyString(passwordHelp, 'requestedBy');
    builder.optionalTimestamp(passwordHelp, 'resolvedAt');
    builder.optionalNonEmptyString(passwordHelp, 'resolvedBy');
    builder.optionalTimestamp(passwordHelp, 'updatedAt');
    final status = passwordHelp['status'];
    if (status is! String) {
      return;
    }
    final normalized = status.trim().toLowerCase();
    if (!_allowedSupportPasswordHelpStatus.contains(normalized)) {
      if (isWrite) {
        builder.critical('support.passwordHelp.status inválido: $status.');
      } else {
        builder.warn('support.passwordHelp.status inválido: $status.');
      }
    }
  }

  void _validateManagerPermissions(
    FirestoreValidationBuilder builder,
    Map<String, dynamic> data, {
    required bool isWrite,
  }) {
    final permissionsRaw = data['managerPermissions'];
    if (permissionsRaw == null) {
      return;
    }
    if (permissionsRaw is! Map) {
      if (isWrite) {
        builder.critical('managerPermissions deve ser mapa.');
      } else {
        builder.warn('managerPermissions deve ser mapa.');
      }
      return;
    }

    final permissions = Map<String, dynamic>.from(permissionsRaw);
    for (final key in permissions.keys) {
      if (_allowedManagerPermissionKeys.contains(key)) {
        continue;
      }
      if (isWrite) {
        builder.critical('managerPermissions.$key não é permitido.');
      } else {
        builder.warn('managerPermissions.$key não é permitido.');
      }
    }
    for (final key in _allowedManagerPermissionKeys) {
      if (key == 'updatedAt' || key == 'updatedBy') {
        continue;
      }
      builder.optionalBool(permissions, key);
    }
    builder.optionalTimestamp(permissions, 'updatedAt');
    builder.optionalNonEmptyString(permissions, 'updatedBy');
  }
}
