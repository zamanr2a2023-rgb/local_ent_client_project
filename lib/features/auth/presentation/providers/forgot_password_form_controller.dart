import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers/auth_domain_providers.dart';
import '../../domain/entities/password_help_request_result.dart';
import '../../domain/usecases/request_password_help.dart';
import 'auth_form_state.dart';

final forgotPasswordFormControllerProvider =
    StateNotifierProvider<ForgotPasswordFormController, AuthFormState>((ref) {
      return ForgotPasswordFormController(
        ref.watch(requestPasswordHelpProvider),
      );
    });

class ForgotPasswordFormController extends StateNotifier<AuthFormState> {
  ForgotPasswordFormController(this._requestPasswordHelp)
    : super(const AuthFormState.idle());

  final RequestPasswordHelp _requestPasswordHelp;
  PasswordHelpRequestResult? _lastResult;

  PasswordHelpRequestResult? get lastResult => _lastResult;

  Future<void> submit({required String email}) async {
    developer.log(
      'Pedido de recuperação de palavra-passe recebido.',
      name: 'ForgotPasswordFormController',
    );
    final trimmedEmail = email.trim();

    if (trimmedEmail.isEmpty) {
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
    _lastResult = null;
    developer.log(
      'A enviar pedido de recuperação para a camada de domínio.',
      name: 'ForgotPasswordFormController',
    );
    try {
      _lastResult = await _requestPasswordHelp(emailOrLogin: trimmedEmail);
      developer.log(
        'Pedido de recuperação concluído com sucesso.',
        name: 'ForgotPasswordFormController',
      );
      state = state.copyWith(status: AuthFormStatus.success, error: null);
    } catch (error, stackTrace) {
      developer.log(
        'Falha ao processar pedido de recuperação.',
        name: 'ForgotPasswordFormController',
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
      'A limpar erro do formulário de recuperação de palavra-passe.',
      name: 'ForgotPasswordFormController',
    );
    state = state.copyWith(status: AuthFormStatus.idle, error: null);
  }

  void reset() {
    if (state.status == AuthFormStatus.idle && state.error == null) {
      return;
    }
    developer.log(
      'A repor estado do formulário de recuperação.',
      name: 'ForgotPasswordFormController',
    );
    state = const AuthFormState.idle();
    _lastResult = null;
  }
}
