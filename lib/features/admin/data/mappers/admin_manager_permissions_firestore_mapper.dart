import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../auth/domain/entities/manager_permission.dart';
import '../../domain/entities/admin_manager_permissions_entry.dart';

class AdminManagerPermissionsFirestoreMapper {
  const AdminManagerPermissionsFirestoreMapper();

  AdminManagerPermissionsEntry fromJson(Map<String, dynamic> json, String id) {
    final permissionsMap = _toMap(json['managerPermissions']);
    final permissions = <ManagerPermission, bool>{
      for (final permission in ManagerPermission.values)
        permission: permissionsMap[permission.code] == true,
    };
    final hasAnyConfiguredKey = permissionsMap.keys.any(
      (key) => ManagerPermission.fromCode(key) != null,
    );
    final displayName =
        _normalizeString(json['name']) ?? _normalizeString(json['email']) ?? id;
    return AdminManagerPermissionsEntry(
      userId: id,
      displayName: displayName,
      email: _normalizeString(json['email']),
      permissions: permissions,
      isConfigured: hasAnyConfiguredKey,
      updatedAt: _asDateTime(permissionsMap['updatedAt']),
      updatedBy: _normalizeString(permissionsMap['updatedBy']),
    );
  }

  Map<String, dynamic> toCallablePayload({
    required String userId,
    required Map<ManagerPermission, bool> permissions,
  }) {
    return <String, dynamic>{
      'userId': userId.trim(),
      'permissions': <String, dynamic>{
        for (final entry in permissions.entries) entry.key.code: entry.value,
      },
    };
  }

  Map<String, dynamic> _toMap(Object? value) {
    if (value is Map<String, dynamic>) {
      return value;
    }
    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }
    return <String, dynamic>{};
  }

  DateTime? _asDateTime(Object? value) {
    if (value is Timestamp) {
      return value.toDate();
    }
    if (value is DateTime) {
      return value;
    }
    return null;
  }

  String? _normalizeString(Object? value) {
    if (value is! String) {
      return null;
    }
    final normalized = value.trim();
    return normalized.isEmpty ? null : normalized;
  }
}
