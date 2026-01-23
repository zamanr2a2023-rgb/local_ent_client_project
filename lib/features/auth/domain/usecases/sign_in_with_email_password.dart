import '../repositories/auth_repository.dart';

class SignInWithEmailPassword {
  final AuthRepository repository;

  const SignInWithEmailPassword(this.repository);

  Future<void> call({
    required String email,
    required String password,
  }) {
    return repository.signInWithEmailPassword(
      email: email,
      password: password,
    );
  }
}
