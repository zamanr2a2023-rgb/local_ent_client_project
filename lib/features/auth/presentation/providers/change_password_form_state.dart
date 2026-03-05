import 'package:flutter/foundation.dart';

enum ChangePasswordFormStatus { idle, loading, success, error }

enum ChangePasswordFormError {
  missingFields,
  passwordTooShort,
  passwordMismatch,
  wrongCurrentPassword,
  weakPassword,
  requiresRecentLogin,
  providerUnsupported,
  requestFailed,
}

@immutable
class ChangePasswordFormState {
  const ChangePasswordFormState({
    required this.status,
    this.error,
  });

  const ChangePasswordFormState.idle()
    : this(status: ChangePasswordFormStatus.idle);

  final ChangePasswordFormStatus status;
  final ChangePasswordFormError? error;

  bool get isLoading => status == ChangePasswordFormStatus.loading;

  ChangePasswordFormState copyWith({
    ChangePasswordFormStatus? status,
    ChangePasswordFormError? error,
  }) {
    return ChangePasswordFormState(
      status: status ?? this.status,
      error: error,
    );
  }
}
