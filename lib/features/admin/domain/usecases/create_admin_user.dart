import '../entities/admin_user_draft.dart';
import '../repositories/admin_users_repository.dart';

class CreateAdminUser {
  final AdminUsersRepository repository;

  const CreateAdminUser(this.repository);

  Future<String> call(AdminUserDraft draft) {
    return repository.createUser(draft);
  }
}
