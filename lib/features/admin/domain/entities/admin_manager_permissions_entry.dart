import '../../../auth/domain/entities/manager_permission.dart';

class AdminManagerPermissionsEntry {
  const AdminManagerPermissionsEntry({
    required this.userId,
    required this.displayName,
    required this.email,
    required this.permissions,
    required this.isConfigured,
    this.updatedAt,
    this.updatedBy,
  });

  final String userId;
  final String displayName;
  final String? email;
  final Map<ManagerPermission, bool> permissions;
  final bool isConfigured;
  final DateTime? updatedAt;
  final String? updatedBy;
}
