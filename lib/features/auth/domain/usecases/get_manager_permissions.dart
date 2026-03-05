import '../entities/manager_permissions_snapshot.dart';
import '../repositories/auth_repository.dart';

class GetManagerPermissions {
  const GetManagerPermissions(this._repository);

  final AuthRepository _repository;

  Future<ManagerPermissionsSnapshot> call({
    bool forceRefresh = false,
  }) {
    return _repository.fetchManagerPermissions(forceRefresh: forceRefresh);
  }
}
