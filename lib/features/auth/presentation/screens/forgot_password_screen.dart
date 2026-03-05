import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_transport/l10n/app_localizations.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../app/ui/components/app_button.dart';
import '../../../../core/presentation/validators/app_validators.dart';
import '../../../../core/presentation/validators/form_focus_helper.dart';
import '../models/forgot_password_navigation_args.dart';
import '../providers/auth_form_state.dart';
import '../providers/forgot_password_form_controller.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailFieldKey = GlobalKey<FormFieldState<String>>();
  late final TextEditingController _emailController;
  late final FocusNode _emailFocusNode;
  bool _didApplyPrefill = false;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController();
    _emailFocusNode = FocusNode();
    ref.read(forgotPasswordFormControllerProvider.notifier).reset();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _emailFocusNode.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_didApplyPrefill) {
      return;
    }
    _didApplyPrefill = true;
    final args =
        ModalRoute.of(context)?.settings.arguments
            as ForgotPasswordNavigationArgs?;
    final prefilledEmail = args?.prefilledEmail.trim();
    if (prefilledEmail == null || prefilledEmail.isEmpty) {
      return;
    }
    developer.log(
      'A aplicar prefill do email no ecrã de recuperação.',
      name: 'ForgotPasswordScreen',
    );
    _emailController.text = prefilledEmail;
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

  Future<void> _handleSubmit(
    ForgotPasswordFormController formController,
  ) async {
    final isValid = await FormFocusHelper.focusFirstInvalidOnSubmit(
      context: context,
      formKey: _formKey,
      orderedTargets: <FormFieldFocusTarget>[
        FormFieldFocusTarget(
          fieldKey: _emailFieldKey,
          focusNode: _emailFocusNode,
        ),
      ],
    );
    if (!isValid) {
      return;
    }
    if (!mounted) {
      return;
    }
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.forgotPasswordConfirmTitle),
        content: Text(l10n.forgotPasswordConfirmMessage),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.settingsSignOutCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.forgotPasswordConfirmAction),
          ),
        ],
      ),
    );
    if (confirmed != true) {
      return;
    }
    developer.log(
      'Submeter formulário de recuperação de palavra-passe.',
      name: 'ForgotPasswordScreen',
    );
    await formController.submit(email: _emailController.text);
  }

  bool _canSubmit() {
    final email = _emailController.text.trim();
    return RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final formState = ref.watch(forgotPasswordFormControllerProvider);
    final formController = ref.read(
      forgotPasswordFormControllerProvider.notifier,
    );
    final isLoading = formState.isLoading;
    ref.listen<AuthFormState>(forgotPasswordFormControllerProvider, (
      previous,
      next,
    ) {
      if (previous?.status == AuthFormStatus.success ||
          next.status != AuthFormStatus.success) {
        return;
      }
      if (!mounted) {
        return;
      }
      developer.log(
        'Recuperação concluída com sucesso. A regressar ao login.',
        name: 'ForgotPasswordScreen',
      );
      final result = formController.lastResult;
      final notice = _buildSuccessNotice(l10n, result?.supportPhone);
      formController.reset();
      Navigator.of(context).pop(notice);
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l10n.forgotPasswordTitle),
        backgroundColor: AppColors.background,
        elevation: 0,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s24),
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.forgotPasswordSubtitle,
                    style: AppTypography.body,
                  ),
                  const SizedBox(height: AppSpacing.s24),
                  TextFormField(
                    key: _emailFieldKey,
                    controller: _emailController,
                    focusNode: _emailFocusNode,
                    decoration: _inputDecoration(l10n.forgotPasswordEmailLabel),
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.done,
                    validator: AppValidators.email(
                      requiredMessage: l10n.forgotPasswordErrorMissingEmail,
                      invalidMessage: l10n.adminUsersInvalidEmailError,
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
                      label: isLoading
                          ? l10n.forgotPasswordLoadingHelp
                          : l10n.forgotPasswordSubmitHelp,
                      onPressed: isLoading || !_canSubmit()
                          ? null
                          : () => _handleSubmit(formController),
                    ),
                  ),
                ],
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
        return l10n.forgotPasswordErrorMissingEmail;
      case AuthFormError.requestFailed:
        return l10n.forgotPasswordErrorGeneric;
      case null:
        return '';
    }
  }

  String _buildSuccessNotice(AppLocalizations l10n, String? supportPhone) {
    final normalizedPhone = supportPhone?.trim() ?? '';
    if (normalizedPhone.isEmpty) {
      return l10n.forgotPasswordRequestSentSupportNoticeWithoutPhone;
    }
    return l10n.forgotPasswordRequestSentSupportNoticeWithPhone(
      normalizedPhone,
    );
  }
}
