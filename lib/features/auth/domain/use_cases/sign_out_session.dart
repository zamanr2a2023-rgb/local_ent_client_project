import 'dart:developer';

import '../repositories/session_repository.dart';

class SignOutSessionUseCase {
  SignOutSessionUseCase(this._repository);

  final SessionRepository _repository;

  Future<void> execute() async {
    log('Session sign-out requested.', name: 'SignOutSessionUseCase');
    try {
      await _repository.signOut();
      log('Session sign-out completed.', name: 'SignOutSessionUseCase');
    } catch (error, stackTrace) {
      log(
        'Session sign-out failed.',
        name: 'SignOutSessionUseCase',
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }
}
