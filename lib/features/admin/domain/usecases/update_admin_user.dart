import '../entities/admin_user_update.dart';
import '../repositories/admin_users_repository.dart';

class UpdateAdminUser {
  final AdminUsersRepository repository;

  const UpdateAdminUser(this.repository);

  Future<void> call(AdminUserUpdate update) {
    return repository.updateUser(update);
  }
}
