import '../entities/auth_status.dart';
import '../repositories/auth_repository.dart';

class WatchAuthStatus {
  final AuthRepository repository;

  const WatchAuthStatus(this.repository);

  Stream<AuthStatus> call() {
    return repository.watchStatus();
  }
}
