import '../repositories/auth_repository.dart';

class GetCurrentUserId {
  final AuthRepository repository;

  const GetCurrentUserId(this.repository);

  String? call() {
    return repository.currentUserId();
  }
}
