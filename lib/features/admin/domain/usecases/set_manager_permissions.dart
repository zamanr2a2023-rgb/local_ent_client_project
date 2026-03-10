import '../../../auth/domain/entities/manager_permission.dart';
import '../repositories/admin_manager_permissions_repository.dart';

class SetManagerPermissions {
  const SetManagerPermissions(this._repository);

  final AdminManagerPermissionsRepository _repository;

  Future<void> call({
    required String userId,
    required Map<ManagerPermission, bool> permissions,
  }) {
    return _repository.setManagerPermissions(
      userId: userId,
      permissions: permissions,
    );
  }
}
