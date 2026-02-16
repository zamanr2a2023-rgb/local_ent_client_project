import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_transport/l10n/app_localizations.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../app/ui/components/app_button.dart';
import '../providers/auth_form_state.dart';
import '../providers/forgot_password_form_controller.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  late final TextEditingController _emailController;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController();
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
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
    final formState = ref.watch(forgotPasswordFormControllerProvider);
    final formController = ref.read(
      forgotPasswordFormControllerProvider.notifier,
    );
    final isLoading = formState.isLoading;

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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.forgotPasswordSubtitle,
                  style: AppTypography.body,
                ),
                const SizedBox(height: AppSpacing.s24),
                TextFormField(
                  controller: _emailController,
                  decoration: _inputDecoration(l10n.forgotPasswordEmailLabel),
                  keyboardType: TextInputType.emailAddress,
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
                    label: isLoading
                        ? l10n.forgotPasswordLoading
                        : l10n.forgotPasswordSubmit,
                    onPressed: () {
                      developer.log(
                        'Submeter formulário de recuperação de palavra-passe.',
                        name: 'ForgotPasswordScreen',
                      );
                      formController.submit(email: _emailController.text);
                    },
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
        return l10n.forgotPasswordErrorMissingEmail;
      case AuthFormError.requestFailed:
        return l10n.forgotPasswordErrorGeneric;
      case null:
        return '';
    }
  }
}
