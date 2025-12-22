import 'dart:developer';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/use_cases/sign_in.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({required SignInUseCase signInUseCase})
      : _signInUseCase = signInUseCase,
        super(const AuthInitial()) {
    on<AuthSignInRequested>(_onSignInRequested);
    on<AuthErrorCleared>(_onErrorCleared);
  }

  final SignInUseCase _signInUseCase;

  Future<void> _onSignInRequested(
    AuthSignInRequested event,
    Emitter<AuthState> emit,
  ) async {
    final email = event.email.trim();
    final password = event.password;
    if (email.isEmpty || password.isEmpty) {
      log(
        'AuthBloc: missing credentials for sign-in.',
        name: 'AuthBloc',
      );
      emit(const AuthFailure('Email and password are required.'));
      return;
    }

    log('AuthBloc: starting sign-in for $email.', name: 'AuthBloc');
    emit(const AuthLoading());
    try {
      final account = await _signInUseCase.execute(
        SignInRequest(email: email, password: password),
      );
      emit(AuthSuccess(account));
      log('AuthBloc: sign-in succeeded for ${account.id}.', name: 'AuthBloc');
    } catch (error, stackTrace) {
      log(
        'AuthBloc: sign-in failed for $email.',
        name: 'AuthBloc',
        error: error,
        stackTrace: stackTrace,
      );
      emit(AuthFailure(_resolveErrorMessage(error)));
    }
  }

  void _onErrorCleared(AuthErrorCleared event, Emitter<AuthState> emit) {
    log('AuthBloc: clearing error.', name: 'AuthBloc');
    emit(const AuthInitial());
  }

  String _resolveErrorMessage(Object error) {
    if (error is FormatException) {
      return error.message;
    }
    return 'Unable to sign in right now. Please try again.';
  }
}
