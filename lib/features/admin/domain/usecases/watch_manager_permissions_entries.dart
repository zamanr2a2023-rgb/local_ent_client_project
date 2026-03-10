import '../entities/admin_manager_permissions_entry.dart';
import '../repositories/admin_manager_permissions_repository.dart';

class WatchManagerPermissionsEntries {
  const WatchManagerPermissionsEntries(this._repository);

  final AdminManagerPermissionsRepository _repository;

  Stream<List<AdminManagerPermissionsEntry>> call() {
    return _repository.watchManagers();
  }
}
