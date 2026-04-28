import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_transport/l10n/app_localizations.dart';

import '../../../../app/presentation/navigation/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../app/ui/components/app_button.dart';
import '../../../../core/presentation/validators/app_validators.dart';
import '../../../../core/presentation/validators/form_focus_helper.dart';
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
  final _formKey = GlobalKey<FormState>();
  final _emailFieldKey = GlobalKey<FormFieldState<String>>();
  final _passwordFieldKey = GlobalKey<FormFieldState<String>>();
  late final TextEditingController _emailController;
  late final TextEditingController _passwordController;
  late final FocusNode _emailFocusNode;
  late final FocusNode _passwordFocusNode;
  bool _awaitingAuthRedirect = false;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
    _emailFocusNode = FocusNode();
    _passwordFocusNode = FocusNode();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }

  Future<void> _navigateToForgotPassword() async {
    developer.log(
      'A navegar para recuperação de palavra-passe.',
      name: 'LoginScreen',
    );
    final requestNotice = await Navigator.of(context).pushNamed<String>(
      AppRoutes.forgotPassword,
      arguments: ForgotPasswordNavigationArgs(
        prefilledEmail: _emailController.text.trim(),
      ),
    );
    if (!mounted || requestNotice == null || requestNotice.trim().isEmpty) {
      return;
    }
    developer.log(
      'Pedido de recuperação submetido com sucesso. A mostrar confirmação no login.',
      name: 'LoginScreen',
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(requestNotice)),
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

  Future<void> _handleSubmit(LoginFormController formController) async {
    final isValid = await FormFocusHelper.focusFirstInvalidOnSubmit(
      context: context,
      formKey: _formKey,
      orderedTargets: <FormFieldFocusTarget>[
        FormFieldFocusTarget(
          fieldKey: _emailFieldKey,
          focusNode: _emailFocusNode,
        ),
        FormFieldFocusTarget(
          fieldKey: _passwordFieldKey,
          focusNode: _passwordFocusNode,
        ),
      ],
    );
    if (!isValid) {
      return;
    }
    developer.log(
      'Submeter formulário de login.',
      name: 'LoginScreen',
    );
    await formController.submit(
      email: _emailController.text,
      password: _passwordController.text,
    );
  }

  bool _canSubmit() {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    return RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email) &&
        password.isNotEmpty;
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
            child: AutofillGroup(
              child: Form(
                key: _formKey,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.loginSubtitle, style: AppTypography.body),
                    const SizedBox(height: AppSpacing.s24),
                    TextFormField(
                      key: _emailFieldKey,
                      controller: _emailController,
                      focusNode: _emailFocusNode,
                      decoration: _inputDecoration(l10n.loginEmailLabel),
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.username],
                      autocorrect: false,
                      enableSuggestions: false,
                      validator: AppValidators.email(
                        requiredMessage: l10n.loginErrorMissingFields,
                        invalidMessage: l10n.adminUsersInvalidEmailError,
                      ),
                      onChanged: (_) {
                        formController.resetError();
                        setState(() {});
                      },
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    TextFormField(
                      key: _passwordFieldKey,
                      controller: _passwordController,
                      focusNode: _passwordFocusNode,
                      decoration: _inputDecoration(l10n.loginPasswordLabel),
                      obscureText: true,
                      textInputAction: TextInputAction.done,
                      autofillHints: const [AutofillHints.password],
                      autocorrect: false,
                      enableSuggestions: false,
                      validator: AppValidators.requiredTrimmed(
                        message: l10n.loginErrorMissingFields,
                      ),
                      onChanged: (_) {
                        formController.resetError();
                        setState(() {});
                      },
                      onFieldSubmitted: (_) async {
                        if (isLoading || !_canSubmit()) {
                          return;
                        }
                        await _handleSubmit(formController);
                      },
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
                        onPressed: isLoading || !_canSubmit()
                            ? null
                            : () => _handleSubmit(formController),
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
