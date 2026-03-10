import '../repositories/auth_repository.dart';

class GetCurrentUserEmail {
  const GetCurrentUserEmail(this.repository);

  final AuthRepository repository;

  String? call() {
    return repository.currentUserEmail();
  }
}
