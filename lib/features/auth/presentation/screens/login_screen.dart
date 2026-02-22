import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_transport/l10n/app_localizations.dart';

import '../../../../app/presentation/navigation/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../app/ui/components/app_button.dart';
import '../models/forgot_password_navigation_args.dart';
import '../providers/auth_form_state.dart';
import '../providers/auth_status_provider.dart';
import '../providers/login_form_controller.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  late final TextEditingController _emailController;
  late final TextEditingController _passwordController;
  bool _awaitingAuthRedirect = false;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _navigateToForgotPassword() async {
    developer.log(
      'A navegar para recuperação de palavra-passe.',
      name: 'LoginScreen',
    );
    final didRequestReset = await Navigator.of(context).pushNamed<bool>(
      AppRoutes.forgotPassword,
      arguments: ForgotPasswordNavigationArgs(
        prefilledEmail: _emailController.text.trim(),
      ),
    );
    if (!mounted || didRequestReset != true) {
      return;
    }
    developer.log(
      'Pedido de recuperação submetido com sucesso. A mostrar confirmação no login.',
      name: 'LoginScreen',
    );
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.forgotPasswordRequestSentNotice)),
    );
  }

  void _attemptAuthRedirect() {
    final status = ref.read(authStatusProvider).asData?.value;
    if (status == null || !status.isAvailable) {
      return;
    }
    _awaitingAuthRedirect = false;
    developer.log(
      'Estado de autenticação confirmado. A navegar para o router de perfis.',
      name: 'LoginScreen',
    );
    if (!mounted) {
      return;
    }
    Navigator.of(
      context,
    ).pushNamedAndRemoveUntil(AppRoutes.roleRouter, (route) => false);
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: AppTypography.bodySmall,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSpacing.s12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSpacing.s12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSpacing.s12),
        borderSide: const BorderSide(color: AppColors.brand),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final formState = ref.watch(loginFormControllerProvider);
    final formController = ref.read(loginFormControllerProvider.notifier);
    final isLoading = formState.isLoading;

    ref.listen<AuthFormState>(loginFormControllerProvider, (previous, next) {
      if (previous?.status == AuthFormStatus.success ||
          next.status != AuthFormStatus.success) {
        return;
      }
      if (!mounted) {
        return;
      }
      developer.log(
        'Login concluído. A aguardar confirmação do estado de autenticação.',
        name: 'LoginScreen',
      );
      _awaitingAuthRedirect = true;
      _attemptAuthRedirect();
    });

    ref.listen(authStatusProvider, (previous, next) {
      if (!_awaitingAuthRedirect) {
        return;
      }
      final status = next.asData?.value;
      if (status == null || !status.isAvailable) {
        return;
      }
      _attemptAuthRedirect();
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l10n.loginTitle),
        backgroundColor: AppColors.background,
        elevation: 0,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s24),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.loginSubtitle, style: AppTypography.body),
                const SizedBox(height: AppSpacing.s24),
                TextFormField(
                  controller: _emailController,
                  decoration: _inputDecoration(l10n.loginEmailLabel),
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  onChanged: (_) => formController.resetError(),
                ),
                const SizedBox(height: AppSpacing.s16),
                TextFormField(
                  controller: _passwordController,
                  decoration: _inputDecoration(l10n.loginPasswordLabel),
                  obscureText: true,
                  textInputAction: TextInputAction.done,
                  onChanged: (_) => formController.resetError(),
                ),
                if (formState.status == AuthFormStatus.error)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.s16),
                    child: Text(
                      _errorMessage(l10n, formState.error),
                      style: AppTypography.bodySmall.copyWith(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                const SizedBox(height: AppSpacing.s24),
                AbsorbPointer(
                  absorbing: isLoading,
                  child: AppPrimaryButton(
                    label: isLoading ? l10n.loginLoading : l10n.loginSubmit,
                    onPressed: () {
                      developer.log(
                        'Submeter formulário de login.',
                        name: 'LoginScreen',
                      );
                      formController.submit(
                        email: _emailController.text,
                        password: _passwordController.text,
                      );
                    },
                  ),
                ),
                const SizedBox(height: AppSpacing.s16),
                TextButton(
                  onPressed: _navigateToForgotPassword,
                  child: Text(
                    l10n.loginForgotPassword,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.brand,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _errorMessage(AppLocalizations l10n, AuthFormError? error) {
    switch (error) {
      case AuthFormError.missingFields:
        return l10n.loginErrorMissingFields;
      case AuthFormError.requestFailed:
        return l10n.loginErrorGeneric;
      case null:
        return '';
    }
  }
}
