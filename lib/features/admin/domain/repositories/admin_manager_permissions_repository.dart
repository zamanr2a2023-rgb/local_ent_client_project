import '../../../auth/domain/entities/manager_permission.dart';
import '../entities/admin_manager_permissions_entry.dart';

abstract class AdminManagerPermissionsRepository {
  Stream<List<AdminManagerPermissionsEntry>> watchManagers();

  Future<void> setManagerPermissions({
    required String userId,
    required Map<ManagerPermission, bool> permissions,
  });
}
