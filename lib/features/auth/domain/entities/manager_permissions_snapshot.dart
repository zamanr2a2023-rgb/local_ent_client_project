import 'manager_permission.dart';

class ManagerPermissionsSnapshot {
  const ManagerPermissionsSnapshot({
    required this.isConfigured,
    required this.grants,
  });

  factory ManagerPermissionsSnapshot.managerBlocked() {
    return ManagerPermissionsSnapshot(
      isConfigured: false,
      grants: <ManagerPermission, bool>{
        for (final permission in ManagerPermission.values) permission: false,
      },
    );
  }

  factory ManagerPermissionsSnapshot.allowAll() {
    return ManagerPermissionsSnapshot(
      isConfigured: true,
      grants: <ManagerPermission, bool>{
        for (final permission in ManagerPermission.values) permission: true,
      },
    );
  }

  final bool isConfigured;
  final Map<ManagerPermission, bool> grants;

  bool has(ManagerPermission permission) {
    return grants[permission] ?? false;
  }

  ManagerPermissionsSnapshot copyWith({
    bool? isConfigured,
    Map<ManagerPermission, bool>? grants,
  }) {
    return ManagerPermissionsSnapshot(
      isConfigured: isConfigured ?? this.isConfigured,
      grants: grants ?? this.grants,
    );
  }
}
