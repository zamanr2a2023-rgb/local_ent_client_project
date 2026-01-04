import 'dart:developer';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/use_cases/sign_in_session.dart';
import 'auth_event.dart';
import 'auth_failure_reason.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({required SignInSessionUseCase signInSessionUseCase})
      : _signInUseCase = signInSessionUseCase,
        super(const AuthInitial()) {
    on<AuthSignInRequested>(_onSignInRequested);
    on<AuthErrorCleared>(_onErrorCleared);
  }

  final SignInSessionUseCase _signInUseCase;

  Future<void> _onSignInRequested(
    AuthSignInRequested event,
    Emitter<AuthState> emit,
  ) async {
    final email = event.email.trim();
    final password = event.password;
    log('AuthBloc: starting sign-in for $email.', name: 'AuthBloc');
    emit(const AuthLoading());
    try {
      final profile = await _signInUseCase.execute(
        SignInSessionRequest(email: email, password: password),
      );
      emit(AuthSuccess(profile));
      log('AuthBloc: sign-in succeeded for ${profile.id}.', name: 'AuthBloc');
    } catch (error, stackTrace) {
      log(
        'AuthBloc: sign-in failed for $email.',
        name: 'AuthBloc',
        error: error,
        stackTrace: stackTrace,
      );
      emit(AuthFailure(_resolveFailureReason(error)));
    }
  }

  void _onErrorCleared(AuthErrorCleared event, Emitter<AuthState> emit) {
    log('AuthBloc: clearing error.', name: 'AuthBloc');
    emit(const AuthInitial());
  }

  AuthFailureReason _resolveFailureReason(Object error) {
    if (error is FormatException) {
      return AuthFailureReason.invalidEmail;
    }
    if (error is StateError) {
      return AuthFailureReason.invalidCredentials;
    }
    return AuthFailureReason.unknown;
  }
}
