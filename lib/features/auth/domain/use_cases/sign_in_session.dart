import 'dart:developer';

import '../repositories/session_repository.dart';
import '../../../profiles/domain/entities/user_profile.dart';

class SignInSessionUseCase {
  SignInSessionUseCase(this._repository);

  final SessionRepository _repository;

  Future<UserProfile> execute(SignInSessionRequest request) async {
    log(
      'Session sign-in started for email=${request.email}.',
      name: 'SignInSessionUseCase',
    );
    try {
      final profile = await _repository.signIn(
        email: request.email,
        password: request.password,
      );
      log(
        'Session sign-in succeeded for userId=${profile.id}.',
        name: 'SignInSessionUseCase',
      );
      return profile;
    } catch (error, stackTrace) {
      log(
        'Session sign-in failed for email=${request.email}.',
        name: 'SignInSessionUseCase',
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }
}

class SignInSessionRequest {
  const SignInSessionRequest({
    required this.email,
    required this.password,
  });

  final String email;
  final String password;
}
