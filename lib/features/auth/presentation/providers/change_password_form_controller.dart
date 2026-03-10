import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers/auth_domain_providers.dart';
import '../../domain/exceptions/auth_account_exceptions.dart';
import '../../domain/usecases/change_password.dart';
import 'change_password_form_state.dart';

final changePasswordFormControllerProvider =
    StateNotifierProvider<
      ChangePasswordFormController,
      ChangePasswordFormState
    >((ref) {
      return ChangePasswordFormController(ref.watch(changePasswordProvider));
    });

class ChangePasswordFormController
    extends StateNotifier<ChangePasswordFormState> {
  ChangePasswordFormController(this._changePassword)
    : super(const ChangePasswordFormState.idle());

  static const int minPasswordLength = 8;

  final ChangePassword _changePassword;

  Future<void> submit({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    final current = currentPassword.trim();
    final next = newPassword.trim();
    final confirm = confirmPassword.trim();
    if (current.isEmpty || next.isEmpty || confirm.isEmpty) {
      state = state.copyWith(
        status: ChangePasswordFormStatus.error,
        error: ChangePasswordFormError.missingFields,
      );
      return;
    }
    if (next.length < minPasswordLength) {
      state = state.copyWith(
        status: ChangePasswordFormStatus.error,
        error: ChangePasswordFormError.passwordTooShort,
      );
      return;
    }
    if (next != confirm) {
      state = state.copyWith(
        status: ChangePasswordFormStatus.error,
        error: ChangePasswordFormError.passwordMismatch,
      );
      return;
    }

    state = state.copyWith(
      status: ChangePasswordFormStatus.loading,
      error: null,
    );
    try {
      await _changePassword(
        currentPassword: current,
        newPassword: next,
      );
      state = state.copyWith(
        status: ChangePasswordFormStatus.success,
        error: null,
      );
    } on AuthWrongCurrentPasswordException catch (error, stackTrace) {
      developer.log(
        'Palavra-passe atual inválida ao alterar password.',
        name: 'ChangePasswordFormController',
        error: error,
        stackTrace: stackTrace,
      );
      state = state.copyWith(
        status: ChangePasswordFormStatus.error,
        error: ChangePasswordFormError.wrongCurrentPassword,
      );
    } on AuthWeakPasswordException catch (error, stackTrace) {
      developer.log(
        'Nova palavra-passe rejeitada por política de segurança.',
        name: 'ChangePasswordFormController',
        error: error,
        stackTrace: stackTrace,
      );
      state = state.copyWith(
        status: ChangePasswordFormStatus.error,
        error: ChangePasswordFormError.weakPassword,
      );
    } on AuthRequiresRecentLoginException catch (error, stackTrace) {
      developer.log(
        'Reautenticação exigida para alteração de palavra-passe.',
        name: 'ChangePasswordFormController',
        error: error,
        stackTrace: stackTrace,
      );
      state = state.copyWith(
        status: ChangePasswordFormStatus.error,
        error: ChangePasswordFormError.requiresRecentLogin,
      );
    } on AuthPasswordProviderUnsupportedException catch (error, stackTrace) {
      developer.log(
        'Conta não suporta alteração de palavra-passe neste fluxo.',
        name: 'ChangePasswordFormController',
        error: error,
        stackTrace: stackTrace,
      );
      state = state.copyWith(
        status: ChangePasswordFormStatus.error,
        error: ChangePasswordFormError.providerUnsupported,
      );
    } catch (error, stackTrace) {
      developer.log(
        'Falha inesperada ao alterar palavra-passe.',
        name: 'ChangePasswordFormController',
        error: error,
        stackTrace: stackTrace,
      );
      state = state.copyWith(
        status: ChangePasswordFormStatus.error,
        error: ChangePasswordFormError.requestFailed,
      );
    }
  }

  void resetError() {
    if (state.error == null) {
      return;
    }
    state = state.copyWith(
      status: ChangePasswordFormStatus.idle,
      error: null,
    );
  }

  void reset() {
    state = const ChangePasswordFormState.idle();
  }
}
