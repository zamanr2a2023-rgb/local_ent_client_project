import '../entities/auth_status.dart';
import '../repositories/auth_repository.dart';

class GetAuthStatus {
  final AuthRepository repository;

  const GetAuthStatus(this.repository);

  Future<AuthStatus> call() {
    return repository.fetchStatus();
  }
}
