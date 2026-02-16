import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'auth_form_state.dart';

final forgotPasswordFormControllerProvider =
    StateNotifierProvider<ForgotPasswordFormController, AuthFormState>((ref) {
      return ForgotPasswordFormController();
    });

class ForgotPasswordFormController extends StateNotifier<AuthFormState> {
  ForgotPasswordFormController() : super(const AuthFormState.idle());

  Future<void> submit({required String email}) async {
    developer.log(
      'Pedido de recuperação de palavra-passe recebido.',
      name: 'ForgotPasswordFormController',
    );

    if (email.trim().isEmpty) {
      developer.log(
        'Email em falta na recuperação de palavra-passe.',
        name: 'ForgotPasswordFormController',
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
      'Pedido de recuperação encaminhado para a camada de domínio.',
      name: 'ForgotPasswordFormController',
    );
    state = state.copyWith(status: AuthFormStatus.idle, error: null);
  }

  void resetError() {
    if (state.error == null) {
      return;
    }
    developer.log(
      'A limpar erro do formulário de recuperação de palavra-passe.',
      name: 'ForgotPasswordFormController',
    );
    state = state.copyWith(status: AuthFormStatus.idle, error: null);
  }
}
