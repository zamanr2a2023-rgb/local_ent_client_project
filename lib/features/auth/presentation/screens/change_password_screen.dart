import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_transport/l10n/app_localizations.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../app/ui/components/app_button.dart';
import '../../../../core/presentation/validators/form_focus_helper.dart';
import '../providers/change_password_form_controller.dart';
import '../providers/change_password_form_state.dart';

class ChangePasswordScreen extends ConsumerStatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  ConsumerState<ChangePasswordScreen> createState() =>
      _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends ConsumerState<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _currentPasswordFieldKey = GlobalKey<FormFieldState<String>>();
  final _newPasswordFieldKey = GlobalKey<FormFieldState<String>>();
  final _confirmPasswordFieldKey = GlobalKey<FormFieldState<String>>();
  late final TextEditingController _currentPasswordController;
  late final TextEditingController _newPasswordController;
  late final TextEditingController _confirmPasswordController;
  late final FocusNode _currentPasswordFocusNode;
  late final FocusNode _newPasswordFocusNode;
  late final FocusNode _confirmPasswordFocusNode;

  @override
  void initState() {
    super.initState();
    _currentPasswordController = TextEditingController();
    _newPasswordController = TextEditingController();
    _confirmPasswordController = TextEditingController();
    _currentPasswordFocusNode = FocusNode();
    _newPasswordFocusNode = FocusNode();
    _confirmPasswordFocusNode = FocusNode();
    ref.read(changePasswordFormControllerProvider.notifier).reset();
  }

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    _currentPasswordFocusNode.dispose();
    _newPasswordFocusNode.dispose();
    _confirmPasswordFocusNode.dispose();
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

  Future<void> _handleSubmit(ChangePasswordFormController controller) async {
    final isValid = await FormFocusHelper.focusFirstInvalidOnSubmit(
      context: context,
      formKey: _formKey,
      orderedTargets: <FormFieldFocusTarget>[
        FormFieldFocusTarget(
          fieldKey: _currentPasswordFieldKey,
          focusNode: _currentPasswordFocusNode,
        ),
        FormFieldFocusTarget(
          fieldKey: _newPasswordFieldKey,
          focusNode: _newPasswordFocusNode,
        ),
        FormFieldFocusTarget(
          fieldKey: _confirmPasswordFieldKey,
          focusNode: _confirmPasswordFocusNode,
        ),
      ],
    );
    if (!isValid) {
      return;
    }
    await controller.submit(
      currentPassword: _currentPasswordController.text,
      newPassword: _newPasswordController.text,
      confirmPassword: _confirmPasswordController.text,
    );
  }

  bool _canSubmit() {
    final current = _currentPasswordController.text.trim();
    final next = _newPasswordController.text.trim();
    final confirm = _confirmPasswordController.text.trim();
    return current.isNotEmpty &&
        next.length >= ChangePasswordFormController.minPasswordLength &&
        next == confirm;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(changePasswordFormControllerProvider);
    final controller = ref.read(changePasswordFormControllerProvider.notifier);
    final isLoading = state.isLoading;

    ref.listen<ChangePasswordFormState>(changePasswordFormControllerProvider, (
      previous,
      next,
    ) {
      if (previous?.status == ChangePasswordFormStatus.success ||
          next.status != ChangePasswordFormStatus.success) {
        return;
      }
      developer.log(
        'Alteração de palavra-passe concluída com sucesso.',
        name: 'ChangePasswordScreen',
      );
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.changePasswordSuccessMessage)),
      );
      Navigator.of(context).pop();
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l10n.settingsChangePasswordAction),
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
                children: <Widget>[
                  Text(
                    l10n.changePasswordSubtitle,
                    style: AppTypography.body,
                  ),
                  const SizedBox(height: AppSpacing.s24),
                  TextFormField(
                    key: _currentPasswordFieldKey,
                    controller: _currentPasswordController,
                    focusNode: _currentPasswordFocusNode,
                    obscureText: true,
                    decoration: _inputDecoration(
                      l10n.changePasswordCurrentPasswordLabel,
                    ),
                    textInputAction: TextInputAction.next,
                    validator: (value) {
                      return (value ?? '').trim().isEmpty
                          ? l10n.changePasswordMissingFieldsError
                          : null;
                    },
                    onChanged: (_) {
                      controller.resetError();
                      setState(() {});
                    },
                  ),
                  const SizedBox(height: AppSpacing.s16),
                  TextFormField(
                    key: _newPasswordFieldKey,
                    controller: _newPasswordController,
                    focusNode: _newPasswordFocusNode,
                    obscureText: true,
                    decoration: _inputDecoration(
                      l10n.changePasswordNewPasswordLabel,
                    ),
                    textInputAction: TextInputAction.next,
                    validator: (value) {
                      final normalized = (value ?? '').trim();
                      if (normalized.isEmpty) {
                        return l10n.changePasswordMissingFieldsError;
                      }
                      if (normalized.length <
                          ChangePasswordFormController.minPasswordLength) {
                        return l10n.changePasswordMinLengthError(
                          ChangePasswordFormController.minPasswordLength,
                        );
                      }
                      return null;
                    },
                    onChanged: (_) {
                      controller.resetError();
                      setState(() {});
                    },
                  ),
                  const SizedBox(height: AppSpacing.s16),
                  TextFormField(
                    key: _confirmPasswordFieldKey,
                    controller: _confirmPasswordController,
                    focusNode: _confirmPasswordFocusNode,
                    obscureText: true,
                    decoration: _inputDecoration(
                      l10n.changePasswordConfirmPasswordLabel,
                    ),
                    textInputAction: TextInputAction.done,
                    validator: (value) {
                      final normalized = (value ?? '').trim();
                      if (normalized.isEmpty) {
                        return l10n.changePasswordMissingFieldsError;
                      }
                      if (normalized != _newPasswordController.text.trim()) {
                        return l10n.changePasswordMismatchError;
                      }
                      return null;
                    },
                    onChanged: (_) {
                      controller.resetError();
                      setState(() {});
                    },
                    onFieldSubmitted: (_) async {
                      if (isLoading || !_canSubmit()) {
                        return;
                      }
                      await _handleSubmit(controller);
                    },
                  ),
                  if (state.status == ChangePasswordFormStatus.error)
                    Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.s16),
                      child: Text(
                        _errorMessage(l10n, state.error),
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
                          ? l10n.changePasswordLoading
                          : l10n.changePasswordSubmitAction,
                      onPressed: isLoading || !_canSubmit()
                          ? null
                          : () => _handleSubmit(controller),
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

  String _errorMessage(
    AppLocalizations l10n,
    ChangePasswordFormError? error,
  ) {
    switch (error) {
      case ChangePasswordFormError.missingFields:
        return l10n.changePasswordMissingFieldsError;
      case ChangePasswordFormError.passwordTooShort:
        return l10n.changePasswordMinLengthError(
          ChangePasswordFormController.minPasswordLength,
        );
      case ChangePasswordFormError.passwordMismatch:
        return l10n.changePasswordMismatchError;
      case ChangePasswordFormError.wrongCurrentPassword:
        return l10n.changePasswordWrongCurrentPasswordError;
      case ChangePasswordFormError.weakPassword:
        return l10n.changePasswordWeakPasswordError;
      case ChangePasswordFormError.requiresRecentLogin:
        return l10n.changePasswordRequiresRecentLoginError;
      case ChangePasswordFormError.providerUnsupported:
        return l10n.changePasswordProviderUnsupportedError;
      case ChangePasswordFormError.requestFailed:
        return l10n.changePasswordGenericError;
      case null:
        return '';
    }
  }
}
