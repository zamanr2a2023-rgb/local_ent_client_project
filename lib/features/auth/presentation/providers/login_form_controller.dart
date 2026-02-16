import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers/auth_domain_providers.dart';
import '../../domain/usecases/sign_in_with_email_password.dart';
import 'auth_form_state.dart';

final loginFormControllerProvider =
    StateNotifierProvider<LoginFormController, AuthFormState>((ref) {
      return LoginFormController(
        ref.watch(signInWithEmailPasswordProvider),
      );
    });

class LoginFormController extends StateNotifier<AuthFormState> {
  LoginFormController(this._signInWithEmailPassword)
    : super(const AuthFormState.idle());

  final SignInWithEmailPassword _signInWithEmailPassword;

  Future<void> submit({
    required String email,
    required String password,
  }) async {
    developer.log('Pedido de login recebido.', name: 'LoginFormController');

    if (email.trim().isEmpty || password.trim().isEmpty) {
      developer.log(
        'Campos obrigatórios em falta no login.',
        name: 'LoginFormController',
      );
      state = state.copyWith(
        status: AuthFormStatus.error,
        error: AuthFormError.missingFields,
      );
      return;
    }

    state = state.copyWith(status: AuthFormStatus.loading, error: null);
    try {
      await _signInWithEmailPassword(
        email: email.trim(),
        password: password.trim(),
      );
      developer.log(
        'Login efetuado com sucesso.',
        name: 'LoginFormController',
      );
      state = state.copyWith(status: AuthFormStatus.success, error: null);
    } catch (error, stackTrace) {
      developer.log(
        'Falha ao iniciar sessão.',
        name: 'LoginFormController',
        error: error,
        stackTrace: stackTrace,
      );
      state = state.copyWith(
        status: AuthFormStatus.error,
        error: AuthFormError.requestFailed,
      );
    }
  }

  void resetError() {
    if (state.error == null) {
      return;
    }
    developer.log(
      'A limpar erro do formulário de login.',
      name: 'LoginFormController',
    );
    state = state.copyWith(status: AuthFormStatus.idle, error: null);
  }
}
