import 'dart:developer';

import '../repositories/auth_repository.dart';

class SignOutUseCase {
  SignOutUseCase(this._repository);

  final AuthRepository _repository;

  Future<void> execute() async {
    log('Sign-out started.', name: 'SignOutUseCase');
    try {
      await _repository.signOut();
      log('Sign-out succeeded.', name: 'SignOutUseCase');
    } catch (error, stackTrace) {
      log(
        'Sign-out failed.',
        name: 'SignOutUseCase',
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }
}
