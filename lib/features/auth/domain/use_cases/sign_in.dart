import 'dart:developer';

import '../entities/user_account.dart';
import '../repositories/auth_repository.dart';

class SignInUseCase {
  SignInUseCase(this._repository);

  final AuthRepository _repository;

  Future<UserAccount> execute(SignInRequest request) async {
    log('Sign-in started for userId=${request.id}, role=${request.role.name}.',
        name: 'SignInUseCase');
    try {
      final account = await _repository.signIn(
        id: request.id,
        name: request.name,
        role: request.role,
      );
      log('Sign-in succeeded for userId=${account.id}.',
          name: 'SignInUseCase');
      return account;
    } catch (error, stackTrace) {
      log(
        'Sign-in failed for userId=${request.id}.',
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
    required this.id,
    required this.name,
    required this.role,
  });

  final String id;
  final String name;
  final UserRole role;
}
