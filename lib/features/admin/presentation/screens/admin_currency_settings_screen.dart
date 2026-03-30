import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../app/ui/components/app_button.dart';
import '../../../../app/ui/components/contextual_state_view.dart';
import '../../../../core/presentation/validators/app_input_formatters.dart';
import '../../../../core/presentation/validators/app_validators.dart';
import '../../../../core/presentation/validators/form_focus_helper.dart';
import '../../../../core/domain/value_objects/decimal_ratio.dart';
import '../../../../features/auth/application/providers/auth_domain_providers.dart';
import '../../../../features/currency/application/providers/currency_fx_domain_providers.dart';
import '../../../../features/currency/domain/entities/currency_fx_config.dart';
import '../providers/admin_user_display_name_provider.dart';
import '../../../../l10n/app_localizations.dart';

class AdminCurrencySettingsScreen extends ConsumerStatefulWidget {
  const AdminCurrencySettingsScreen({super.key});

  @override
  ConsumerState<AdminCurrencySettingsScreen> createState() =>
      _AdminCurrencySettingsScreenState();
}

class _AdminCurrencySettingsScreenState
    extends ConsumerState<AdminCurrencySettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _cveToEurFieldKey = GlobalKey<FormFieldState<String>>();
  final _cveToUsdFieldKey = GlobalKey<FormFieldState<String>>();
  late final TextEditingController _cveToEurController;
  late final TextEditingController _cveToUsdController;
  late final FocusNode _cveToEurFocusNode;
  late final FocusNode _cveToUsdFocusNode;
  bool _initialized = false;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _cveToEurController = TextEditingController();
    _cveToUsdController = TextEditingController();
    _cveToEurFocusNode = FocusNode();
    _cveToUsdFocusNode = FocusNode();
  }

  @override
  void dispose() {
    _cveToEurController.dispose();
    _cveToUsdController.dispose();
    _cveToEurFocusNode.dispose();
    _cveToUsdFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final configAsync = ref.watch(currencyFxConfigProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(l10n.adminCurrencySettingsTitle)),
      body: SafeArea(
        child: configAsync.when(
          data: (config) {
            _populateInitialValues(config);
            return _buildForm(context, config);
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) {
            developer.log(
              'Falha ao carregar configuração cambial.',
              name: 'AdminCurrencySettingsScreen',
              error: error,
              stackTrace: stackTrace,
            );
            return ContextualStateView(
              title: l10n.adminCurrencySettingsTitle,
              message: l10n.adminCurrencySettingsLoadError,
              primaryActionLabel: l10n.retryAction,
              onPrimaryAction: _reloadConfig,
            );
          },
        ),
      ),
    );
  }

  void _reloadConfig() {
    developer.log(
      'A recarregar configuração cambial por ação do utilizador.',
      name: 'AdminCurrencySettingsScreen',
    );
    ref.invalidate(currencyFxConfigProvider);
  }

  void _populateInitialValues(CurrencyFxConfig? config) {
    if (_initialized || config == null) {
      return;
    }
    _initialized = true;
    _cveToEurController.text = config.cveToEur;
    _cveToUsdController.text = config.cveToUsd;
  }

  Widget _buildForm(BuildContext context, CurrencyFxConfig? config) {
    final l10n = AppLocalizations.of(context);
    final cveToEur = DecimalRatio.parse(_cveToEurController.text);
    final cveToUsd = DecimalRatio.parse(_cveToUsdController.text);
    final hasMissingConfig = config == null;
    final hasInvalidLoadedConfig =
        config != null &&
        (DecimalRatio.parse(config.cveToEur) == null ||
            DecimalRatio.parse(config.cveToUsd) == null);
    final eurToCveText = _formatInverse(cveToEur);
    final usdToCveText = _formatInverse(cveToUsd);
    final updatedAt = config?.updatedAt;
    final updatedBy = config?.updatedBy?.trim();
    final updatedByDisplayNameAsync = updatedBy == null || updatedBy.isEmpty
        ? const AsyncValue<String?>.data(null)
        : ref.watch(adminUserDisplayNameProvider(updatedBy));
    final updatedByLabel = _resolveUpdatedByLabel(
      updatedById: updatedBy,
      updatedByDisplayNameAsync: updatedByDisplayNameAsync,
    );

    return Form(
      key: _formKey,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.s24),
        children: [
          Text(
            l10n.adminCurrencySettingsHeadline,
            style: AppTypography.headline,
          ),
          const SizedBox(height: AppSpacing.s8),
          Text(
            l10n.adminCurrencySettingsDescription,
            style: AppTypography.body,
          ),
          if (hasMissingConfig || hasInvalidLoadedConfig) ...[
            const SizedBox(height: AppSpacing.s12),
            Text(
              hasInvalidLoadedConfig
                  ? l10n.adminCurrencySettingsInvalidConfigWarning
                  : l10n.adminCurrencySettingsMissingConfigWarning,
              style: AppTypography.bodySmall.copyWith(
                color: Theme.of(context).colorScheme.error,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.s24),
          TextFormField(
            key: _cveToEurFieldKey,
            focusNode: _cveToEurFocusNode,
            controller: _cveToEurController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              AppInputFormatters.decimalLocalized(maxDecimalDigits: 8),
            ],
            autovalidateMode: AutovalidateMode.onUserInteraction,
            decoration: InputDecoration(
              labelText: l10n.adminCurrencySettingsCveToEurLabel,
              hintText: '0.00907',
            ),
            validator: AppValidators.decimalRange(
              minValue: '0.00000001',
              maxValue: '0.99999999',
              requiredMessage: l10n.adminCurrencySettingsValidationInvalid,
              invalidMessage: l10n.adminCurrencySettingsValidationInvalid,
              outOfRangeMessage: l10n.adminCurrencySettingsValidationRange,
            ),
            onChanged: (_) => setState(() {
              _errorMessage = null;
            }),
          ),
          const SizedBox(height: AppSpacing.s8),
          Text(
            '${l10n.adminCurrencySettingsEurToCveHelperPrefix} $eurToCveText CVE',
            style: AppTypography.bodySmall,
          ),
          const SizedBox(height: AppSpacing.s16),
          TextFormField(
            key: _cveToUsdFieldKey,
            focusNode: _cveToUsdFocusNode,
            controller: _cveToUsdController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              AppInputFormatters.decimalLocalized(maxDecimalDigits: 8),
            ],
            autovalidateMode: AutovalidateMode.onUserInteraction,
            decoration: InputDecoration(
              labelText: l10n.adminCurrencySettingsCveToUsdLabel,
              hintText: '0.0101',
            ),
            validator: AppValidators.decimalRange(
              minValue: '0.00000001',
              maxValue: '0.99999999',
              requiredMessage: l10n.adminCurrencySettingsValidationInvalid,
              invalidMessage: l10n.adminCurrencySettingsValidationInvalid,
              outOfRangeMessage: l10n.adminCurrencySettingsValidationRange,
            ),
            onChanged: (_) => setState(() {
              _errorMessage = null;
            }),
          ),
          const SizedBox(height: AppSpacing.s8),
          Text(
            '${l10n.adminCurrencySettingsUsdToCveHelperPrefix} $usdToCveText CVE',
            style: AppTypography.bodySmall,
          ),
          const SizedBox(height: AppSpacing.s16),
          Text(
            _buildLastUpdatedText(
              l10n: l10n,
              updatedAt: updatedAt,
              updatedBy: updatedByLabel,
            ),
            style: AppTypography.caption,
          ),
          if (_errorMessage != null) ...[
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
                ? l10n.adminCurrencySettingsSaving
                : l10n.adminCurrencySettingsSaveAction,
            onPressed: _isSaving || !_canSubmit()
                ? null
                : () => _handleSave(config),
          ),
        ],
      ),
    );
  }

  Future<void> _handleSave(CurrencyFxConfig? currentConfig) async {
    final l10n = AppLocalizations.of(context);
    final isValid = await FormFocusHelper.focusFirstInvalidOnSubmit(
      context: context,
      formKey: _formKey,
      orderedTargets: <FormFieldFocusTarget>[
        FormFieldFocusTarget(
          fieldKey: _cveToEurFieldKey,
          focusNode: _cveToEurFocusNode,
        ),
        FormFieldFocusTarget(
          fieldKey: _cveToUsdFieldKey,
          focusNode: _cveToUsdFocusNode,
        ),
      ],
    );
    if (!isValid) {
      return;
    }

    final cveToEur = DecimalRatio.parse(_cveToEurController.text);
    final cveToUsd = DecimalRatio.parse(_cveToUsdController.text);
    if (cveToEur == null || cveToUsd == null) {
      setState(() {
        _errorMessage = l10n.adminCurrencySettingsValidationInvalid;
      });
      return;
    }
    if (cveToEur.numerator >= cveToEur.denominator ||
        cveToUsd.numerator >= cveToUsd.denominator) {
      setState(() {
        _errorMessage = l10n.adminCurrencySettingsValidationRange;
      });
      return;
    }

    final adminId = ref.read(getCurrentUserIdProvider)();
    if (adminId == null || adminId.trim().isEmpty) {
      setState(() {
        _errorMessage = l10n.adminCurrencySettingsValidationMissingAdmin;
      });
      return;
    }

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });
    try {
      await ref.read(saveCurrencyFxConfigProvider)(
        CurrencyFxConfigDraft(
          cveToEur: _cveToEurController.text.trim(),
          cveToUsd: _cveToUsdController.text.trim(),
          updatedBy: adminId,
          version: (currentConfig?.version ?? 0) + 1,
        ),
      );
      if (!mounted) {
        return;
      }
      ref.invalidate(currencyFxConfigProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.adminCurrencySettingsSaveSuccess)),
      );
    } catch (error, stackTrace) {
      developer.log(
        'Falha ao guardar FX.',
        name: 'AdminCurrencySettingsScreen',
        error: error,
        stackTrace: stackTrace,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _errorMessage = l10n.adminCurrencySettingsSaveError;
      });
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  bool _canSubmit() {
    final cveToEur = DecimalRatio.parse(_cveToEurController.text);
    final cveToUsd = DecimalRatio.parse(_cveToUsdController.text);
    if (cveToEur == null || cveToUsd == null) {
      return false;
    }
    final eurValid =
        cveToEur.numerator > BigInt.zero &&
        cveToEur.numerator < cveToEur.denominator;
    final usdValid =
        cveToUsd.numerator > BigInt.zero &&
        cveToUsd.numerator < cveToUsd.denominator;
    return eurValid && usdValid;
  }

  String _formatInverse(DecimalRatio? ratio) {
    if (ratio == null || ratio.numerator <= BigInt.zero) {
      return '--';
    }
    final scaled = _roundHalfUp(
      numerator: ratio.denominator * BigInt.from(100),
      denominator: ratio.numerator,
    );
    final integer = scaled ~/ BigInt.from(100);
    final decimal = (scaled % BigInt.from(100)).abs().toString().padLeft(
      2,
      '0',
    );
    return '$integer.$decimal';
  }

  String _buildLastUpdatedText({
    required AppLocalizations l10n,
    required DateTime? updatedAt,
    required String? updatedBy,
  }) {
    if (updatedAt == null || updatedBy == null || updatedBy.isEmpty) {
      return l10n.adminCurrencySettingsLastUpdatedUnknown;
    }
    final date = updatedAt.toLocal();
    final dateLabel =
        '${date.year.toString().padLeft(4, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')} '
        '${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}';
    return l10n.adminCurrencySettingsLastUpdated(dateLabel, updatedBy);
  }

  String? _resolveUpdatedByLabel({
    required String? updatedById,
    required AsyncValue<String?> updatedByDisplayNameAsync,
  }) {
    final resolvedDisplayName = updatedByDisplayNameAsync.valueOrNull?.trim();
    if (resolvedDisplayName != null && resolvedDisplayName.isNotEmpty) {
      return resolvedDisplayName;
    }
    return updatedById;
  }

  BigInt _roundHalfUp({
    required BigInt numerator,
    required BigInt denominator,
  }) {
    final isNegative = numerator.isNegative;
    final absNumerator = numerator.abs();
    final rounded =
        (absNumerator + (denominator ~/ BigInt.from(2))) ~/ denominator;
    return isNegative ? -rounded : rounded;
  }
}
