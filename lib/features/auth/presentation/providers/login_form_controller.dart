import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'auth_form_state.dart';

final loginFormControllerProvider =
    StateNotifierProvider<LoginFormController, AuthFormState>((ref) {
  return LoginFormController();
});

class LoginFormController extends StateNotifier<AuthFormState> {
  LoginFormController() : super(const AuthFormState.idle());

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
    await Future<void>.delayed(const Duration(milliseconds: 600));
    developer.log(
      'Pedido de login encaminhado para a camada de domínio.',
      name: 'LoginFormController',
    );
    state = state.copyWith(status: AuthFormStatus.idle, error: null);
  }

  void resetError() {
    if (state.error == null) {
      return;
    }
    developer.log('A limpar erro do formulário de login.',
        name: 'LoginFormController');
    state = state.copyWith(status: AuthFormStatus.idle, error: null);
  }
}
