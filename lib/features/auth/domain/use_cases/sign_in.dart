import 'dart:developer';

import '../entities/user_account.dart';
import '../repositories/auth_repository.dart';

class SignInUseCase {
  SignInUseCase(this._repository);

  final AuthRepository _repository;

  Future<UserAccount> execute(SignInRequest request) async {
    log(
      'Sign-in started for email=${request.email}.',
      name: 'SignInUseCase',
    );
    try {
      final account = await _repository.signIn(
        email: request.email,
        password: request.password,
      );
      log('Sign-in succeeded for userId=${account.id}.',
          name: 'SignInUseCase');
      return account;
    } catch (error, stackTrace) {
      log(
        'Sign-in failed for email=${request.email}.',
        name: 'SignInUseCase',
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }
}

class SignInRequest {
  const SignInRequest({
    required this.email,
    required this.password,
  });

  final String email;
  final String password;
}
