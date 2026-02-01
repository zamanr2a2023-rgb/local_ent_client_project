import '../entities/admin_user.dart';
import '../repositories/admin_users_repository.dart';

class WatchAdminUsers {
  final AdminUsersRepository repository;

  const WatchAdminUsers(this.repository);

  Stream<List<AdminUser>> call() {
    return repository.watchUsers();
  }
}
