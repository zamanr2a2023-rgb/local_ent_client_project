import 'package:flutter/foundation.dart';

enum AuthFormStatus { idle, loading, success, error }

enum AuthFormError { missingFields, requestFailed }

@immutable
class AuthFormState {
  const AuthFormState({
    required this.status,
    this.error,
  });

  const AuthFormState.idle() : this(status: AuthFormStatus.idle);

  final AuthFormStatus status;
  final AuthFormError? error;

  bool get isLoading => status == AuthFormStatus.loading;

  AuthFormState copyWith({
    AuthFormStatus? status,
    AuthFormError? error,
  }) {
    return AuthFormState(
      status: status ?? this.status,
      error: error,
    );
  }
}
