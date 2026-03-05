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
import '../../../auth/application/providers/auth_domain_providers.dart';
import '../../../support/application/providers/support_domain_providers.dart';
import '../../../support/domain/entities/support_contact_config.dart';

class AdminSupportSettingsScreen extends ConsumerStatefulWidget {
  const AdminSupportSettingsScreen({super.key});

  @override
  ConsumerState<AdminSupportSettingsScreen> createState() =>
      _AdminSupportSettingsScreenState();
}

class _AdminSupportSettingsScreenState
    extends ConsumerState<AdminSupportSettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneFieldKey = GlobalKey<FormFieldState<String>>();
  late final TextEditingController _phoneController;
  late final FocusNode _phoneFocusNode;
  bool _initialized = false;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _phoneController = TextEditingController();
    _phoneFocusNode = FocusNode();
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _phoneFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final supportConfigAsync = ref.watch(supportContactConfigStreamProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l10n.adminSupportSettingsTitle),
      ),
      body: SafeArea(
        child: supportConfigAsync.when(
          data: (config) {
            _populateInitialValue(config);
            return _buildForm(config);
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) {
            developer.log(
              'Falha ao carregar configuração de suporte.',
              name: 'AdminSupportSettingsScreen',
              error: error,
              stackTrace: stackTrace,
            );
            return Center(
              child: Text(
                l10n.adminSupportSettingsLoadError,
                style: AppTypography.body,
              ),
            );
          },
        ),
      ),
    );
  }

  void _populateInitialValue(SupportContactConfig? config) {
    if (_initialized || config == null) {
      return;
    }
    _initialized = true;
    _phoneController.text = config.supportPhone;
  }

  Widget _buildForm(SupportContactConfig? currentConfig) {
    final l10n = AppLocalizations.of(context);
    final updatedAt = currentConfig?.updatedAt;
    final updatedBy = currentConfig?.updatedBy?.trim();

    return Form(
      key: _formKey,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.s24),
        children: <Widget>[
          Text(
            l10n.adminSupportSettingsHeadline,
            style: AppTypography.headline,
          ),
          const SizedBox(height: AppSpacing.s8),
          Text(
            l10n.adminSupportSettingsDescription,
            style: AppTypography.body,
          ),
          const SizedBox(height: AppSpacing.s24),
          TextFormField(
            key: _phoneFieldKey,
            focusNode: _phoneFocusNode,
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(
              labelText: l10n.adminSupportSettingsPhoneLabel,
              hintText: '+238 999 00 00',
            ),
            validator: AppValidators.phoneBasic(
              requiredMessage: l10n.adminSupportSettingsPhoneRequiredError,
              invalidMessage: l10n.adminSupportSettingsPhoneInvalidError,
            ),
            onChanged: (_) {
              if (_errorMessage == null) {
                return;
              }
              setState(() {
                _errorMessage = null;
              });
            },
          ),
          const SizedBox(height: AppSpacing.s12),
          Text(
            _buildUpdatedMetadata(
              l10n: l10n,
              updatedAt: updatedAt,
              updatedBy: updatedBy,
            ),
            style: AppTypography.caption,
          ),
          if (_errorMessage != null) ...<Widget>[
            const SizedBox(height: AppSpacing.s12),
            Text(
              _errorMessage!,
              style: AppTypography.bodySmall.copyWith(
                color: Theme.of(context).colorScheme.error,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.s24),
          AppPrimaryButton(
            label: _isSaving
                ? l10n.adminSupportSettingsSaving
                : l10n.adminSupportSettingsSaveAction,
            onPressed: _isSaving ? null : () => _handleSave(currentConfig),
          ),
        ],
      ),
    );
  }

  Future<void> _handleSave(SupportContactConfig? currentConfig) async {
    final l10n = AppLocalizations.of(context);
    final isValid = await FormFocusHelper.focusFirstInvalidOnSubmit(
      context: context,
      formKey: _formKey,
      orderedTargets: <FormFieldFocusTarget>[
        FormFieldFocusTarget(
          fieldKey: _phoneFieldKey,
          focusNode: _phoneFocusNode,
        ),
      ],
    );
    if (!isValid) {
      return;
    }

    final adminId = ref.read(getCurrentUserIdProvider)();
    if (adminId == null || adminId.trim().isEmpty) {
      setState(() {
        _errorMessage = l10n.adminSupportSettingsMissingAdminError;
      });
      return;
    }

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      final currentVersion = currentConfig?.version ?? 0;
      await ref.read(saveSupportContactConfigProvider)(
        SupportContactConfigDraft(
          supportPhone: _phoneController.text.trim(),
          updatedBy: adminId,
          version: currentVersion + 1,
        ),
      );
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.adminSupportSettingsSaveSuccess),
        ),
      );
    } catch (error, stackTrace) {
      developer.log(
        'Falha ao guardar configuração de suporte.',
        name: 'AdminSupportSettingsScreen',
        error: error,
        stackTrace: stackTrace,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _errorMessage = l10n.adminSupportSettingsSaveError;
      });
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  String _buildUpdatedMetadata({
    required AppLocalizations l10n,
    required DateTime? updatedAt,
    required String? updatedBy,
  }) {
    if (updatedAt == null || updatedBy == null || updatedBy.isEmpty) {
      return l10n.adminSupportSettingsLastUpdatedUnknown;
    }
    final localDate = updatedAt.toLocal();
    final dateLabel =
        '${localDate.day.toString().padLeft(2, '0')}/'
        '${localDate.month.toString().padLeft(2, '0')}/'
        '${localDate.year.toString().padLeft(4, '0')} '
        '${localDate.hour.toString().padLeft(2, '0')}:'
        '${localDate.minute.toString().padLeft(2, '0')}';
    return l10n.adminSupportSettingsLastUpdated(dateLabel, updatedBy);
  }
}
