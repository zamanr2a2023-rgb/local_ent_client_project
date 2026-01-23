import '../entities/profile_role.dart';
import '../repositories/auth_repository.dart';

class GetProfileRole {
  final AuthRepository repository;

  const GetProfileRole(this.repository);

  Future<ProfileRole> call() {
    return repository.fetchProfileRole();
  }
}
