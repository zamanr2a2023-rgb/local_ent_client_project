import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_transport/l10n/app_localizations.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../app/ui/components/app_button.dart';
import '../../../../app/ui/components/contextual_state_view.dart';
import '../../../../core/presentation/validators/app_input_formatters.dart';
import '../../../../core/presentation/validators/app_validators.dart';
import '../../../../core/presentation/validators/form_focus_helper.dart';
import '../../../auth/application/providers/auth_domain_providers.dart';
import '../../application/providers/operational_monitoring_config_domain_providers.dart';
import '../../domain/entities/operational_monitoring_config.dart';
import '../providers/operational_monitoring_config_providers.dart';
import '../providers/operational_monitoring_updated_by_label_provider.dart';

class OperationalMonitoringSettingsScreen extends ConsumerStatefulWidget {
  const OperationalMonitoringSettingsScreen({super.key});

  @override
  ConsumerState<OperationalMonitoringSettingsScreen> createState() =>
      _OperationalMonitoringSettingsScreenState();
}

class _OperationalMonitoringSettingsScreenState
    extends ConsumerState<OperationalMonitoringSettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  final Map<String, GlobalKey<FormFieldState<String>>> _fieldKeys =
      <String, GlobalKey<FormFieldState<String>>>{};
  final Map<String, TextEditingController> _controllers =
      <String, TextEditingController>{};
  final Map<String, FocusNode> _focusNodes = <String, FocusNode>{};
  bool _initialized = false;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    for (final focusNode in _focusNodes.values) {
      focusNode.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final configAsync = ref.watch(operationalMonitoringConfigStreamProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(l10n.operationalMonitoringSettingsTitle)),
      body: SafeArea(
        child: configAsync.when(
          data: (config) {
            _populateInitialValues(config);
            return _buildForm(context, config);
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) {
            developer.log(
              'Falha ao carregar configuração de monitorização operacional.',
              name: 'OperationalMonitoringSettingsScreen',
              error: error,
              stackTrace: stackTrace,
            );
            return ContextualStateView(
              title: l10n.operationalMonitoringSettingsTitle,
              message: l10n.operationalMonitoringSettingsLoadError,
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
      'A recarregar configuração de monitorização operacional.',
      name: 'OperationalMonitoringSettingsScreen',
    );
    ref.invalidate(operationalMonitoringConfigStreamProvider);
    ref.invalidate(getOperationalMonitoringConfigProvider);
  }

  void _populateInitialValues(OperationalMonitoringConfig? config) {
    if (_initialized || config == null) {
      return;
    }
    _initialized = true;
    final values = <String, double>{
      _FieldId.dropoffWaitingRadiusMeters: config.dropoffWaitingRadiusMeters,
      _FieldId.postDropoffGracePeriodMinutes:
          config.postDropoffGracePeriodMinutes,
      _FieldId.routeDeviationCorridorMeters:
          config.routeDeviationCorridorMeters,
      _FieldId.sustainedDeviationThresholdSeconds:
          config.sustainedDeviationThresholdSeconds,
      _FieldId.activeTripVarianceToleranceKm:
          config.activeTripVarianceToleranceKm,
      _FieldId.activeTripVarianceTolerancePct:
          config.activeTripVarianceTolerancePct,
      _FieldId.postDropoffLocalMovementAllowanceKm:
          config.postDropoffLocalMovementAllowanceKm,
      _FieldId.postDropoffVarianceToleranceKm:
          config.postDropoffVarianceToleranceKm,
      _FieldId.postDropoffVarianceTolerancePct:
          config.postDropoffVarianceTolerancePct,
      _FieldId.noTripLocalMovementAllowanceKm:
          config.noTripLocalMovementAllowanceKm,
      _FieldId.noTripMovementGracePeriodMinutes:
          config.noTripMovementGracePeriodMinutes,
      _FieldId.nextAssignmentSuppressionLookaheadMinutes:
          config.nextAssignmentSuppressionLookaheadMinutes,
      _FieldId.staleTelemetryThresholdSeconds:
          config.staleTelemetryThresholdSeconds,
      _FieldId.incidentClearanceThresholdSeconds:
          config.incidentClearanceThresholdSeconds,
      _FieldId.replaySampleMinDistanceMeters:
          config.replaySampleMinDistanceMeters,
      _FieldId.replaySampleMinIntervalSeconds:
          config.replaySampleMinIntervalSeconds,
      _FieldId.approvalDestinationArrivalRadiusMeters:
          config.approvalDestinationArrivalRadiusMeters,
    };
    for (final entry in values.entries) {
      _controllerFor(entry.key).text = _formatNumber(entry.value);
    }
  }

  Widget _buildForm(BuildContext context, OperationalMonitoringConfig? config) {
    final l10n = AppLocalizations.of(context);
    final sections = _buildSections(l10n);
    final updatedBy = config?.updatedBy?.trim();
    final updatedByLabelAsync = updatedBy == null || updatedBy.isEmpty
        ? const AsyncValue<String?>.data(null)
        : ref.watch(operationalMonitoringUpdatedByLabelProvider(updatedBy));
    final updatedByLabel = updatedByLabelAsync.valueOrNull?.trim();

    return Form(
      key: _formKey,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.s24),
        children: <Widget>[
          Text(
            l10n.operationalMonitoringSettingsHeadline,
            style: AppTypography.headline,
          ),
          const SizedBox(height: AppSpacing.s8),
          Text(
            l10n.operationalMonitoringSettingsDescription,
            style: AppTypography.body,
          ),
          const SizedBox(height: AppSpacing.s16),
          _ConfigurationOverviewCard(
            metadataLabel: config == null
                ? l10n.operationalMonitoringSettingsMissingConfigWarning
                : _buildConfigMetadata(
                    l10n,
                    config,
                    updatedByLabel?.isNotEmpty ?? false
                        ? updatedByLabel!
                        : updatedBy,
                  ),
            isMissingConfig: config == null,
            config: config,
          ),
          const SizedBox(height: AppSpacing.s24),
          for (final section in sections) ...<Widget>[
            _SettingsSectionCard(
              section: section,
              buildField: (field) => _buildFieldCard(context, field),
            ),
            const SizedBox(height: AppSpacing.s16),
          ],
          if (_errorMessage != null) ...<Widget>[
            Text(
              _errorMessage!,
              style: AppTypography.bodySmall.copyWith(
                color: Theme.of(context).colorScheme.error,
              ),
            ),
            const SizedBox(height: AppSpacing.s16),
          ],
          AppPrimaryButton(
            label: _isSaving
                ? l10n.operationalMonitoringSettingsSaving
                : l10n.operationalMonitoringSettingsSaveAction,
            onPressed: _isSaving ? null : _handleSave,
          ),
        ],
      ),
    );
  }

  Future<void> _handleSave() async {
    final l10n = AppLocalizations.of(context);
    final isValid = await FormFocusHelper.focusFirstInvalidOnSubmit(
      context: context,
      formKey: _formKey,
      orderedTargets: _buildFocusTargets(),
    );
    if (!isValid) {
      return;
    }

    final updatedBy = ref.read(getCurrentUserIdProvider)();
    if (updatedBy == null || updatedBy.trim().isEmpty) {
      setState(() {
        _errorMessage = l10n.operationalMonitoringSettingsMissingAdminError;
      });
      return;
    }

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      developer.log(
        'A guardar configuração de monitorização operacional com ${_controllers.length} parâmetros.',
        name: 'OperationalMonitoringSettingsScreen',
      );
      await ref.read(saveOperationalMonitoringConfigProvider)(
        OperationalMonitoringConfigDraft(
          dropoffWaitingRadiusMeters: _readDouble(
            _FieldId.dropoffWaitingRadiusMeters,
          ),
          postDropoffGracePeriodMinutes: _readDouble(
            _FieldId.postDropoffGracePeriodMinutes,
          ),
          routeDeviationCorridorMeters: _readDouble(
            _FieldId.routeDeviationCorridorMeters,
          ),
          sustainedDeviationThresholdSeconds: _readDouble(
            _FieldId.sustainedDeviationThresholdSeconds,
          ),
          activeTripVarianceToleranceKm: _readDouble(
            _FieldId.activeTripVarianceToleranceKm,
          ),
          activeTripVarianceTolerancePct: _readDouble(
            _FieldId.activeTripVarianceTolerancePct,
          ),
          postDropoffLocalMovementAllowanceKm: _readDouble(
            _FieldId.postDropoffLocalMovementAllowanceKm,
          ),
          postDropoffVarianceToleranceKm: _readDouble(
            _FieldId.postDropoffVarianceToleranceKm,
          ),
          postDropoffVarianceTolerancePct: _readDouble(
            _FieldId.postDropoffVarianceTolerancePct,
          ),
          noTripLocalMovementAllowanceKm: _readDouble(
            _FieldId.noTripLocalMovementAllowanceKm,
          ),
          noTripMovementGracePeriodMinutes: _readDouble(
            _FieldId.noTripMovementGracePeriodMinutes,
          ),
          nextAssignmentSuppressionLookaheadMinutes: _readDouble(
            _FieldId.nextAssignmentSuppressionLookaheadMinutes,
          ),
          staleTelemetryThresholdSeconds: _readDouble(
            _FieldId.staleTelemetryThresholdSeconds,
          ),
          incidentClearanceThresholdSeconds: _readDouble(
            _FieldId.incidentClearanceThresholdSeconds,
          ),
          replaySampleMinDistanceMeters: _readDouble(
            _FieldId.replaySampleMinDistanceMeters,
          ),
          replaySampleMinIntervalSeconds: _readDouble(
            _FieldId.replaySampleMinIntervalSeconds,
          ),
          approvalDestinationArrivalRadiusMeters: _readDouble(
            _FieldId.approvalDestinationArrivalRadiusMeters,
          ),
          updatedBy: updatedBy,
        ),
      );
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.operationalMonitoringSettingsSaveSuccess),
        ),
      );
    } catch (error, stackTrace) {
      developer.log(
        'Falha ao guardar configuração de monitorização operacional.',
        name: 'OperationalMonitoringSettingsScreen',
        error: error,
        stackTrace: stackTrace,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _errorMessage = l10n.operationalMonitoringSettingsSaveError;
      });
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  List<_SettingsSection> _buildSections(AppLocalizations l10n) {
    return <_SettingsSection>[
      _SettingsSection(
        title: l10n.operationalMonitoringSettingsSectionDeviationTitle,
        description: l10n.operationalMonitoringSettingsSectionDeviationBody,
        fields: <_SettingsField>[
          _SettingsField(
            id: _FieldId.routeDeviationCorridorMeters,
            label:
                l10n.operationalMonitoringSettingsRouteDeviationCorridorLabel,
            helperText:
                l10n.operationalMonitoringSettingsRouteDeviationCorridorHelper,
            hintText: '300',
            minValue: '1',
            maxValue: '5000',
          ),
          _SettingsField(
            id: _FieldId.sustainedDeviationThresholdSeconds,
            label: l10n
                .operationalMonitoringSettingsSustainedDeviationThresholdLabel,
            helperText: l10n
                .operationalMonitoringSettingsSustainedDeviationThresholdHelper,
            hintText: '180',
            minValue: '1',
            maxValue: '7200',
          ),
          _SettingsField(
            id: _FieldId.activeTripVarianceToleranceKm,
            label: l10n.operationalMonitoringSettingsActiveTripVarianceKmLabel,
            helperText:
                l10n.operationalMonitoringSettingsActiveTripVarianceKmHelper,
            hintText: '1,5',
            minValue: '0',
            maxValue: '100',
          ),
          _SettingsField(
            id: _FieldId.activeTripVarianceTolerancePct,
            label: l10n.operationalMonitoringSettingsActiveTripVariancePctLabel,
            helperText:
                l10n.operationalMonitoringSettingsActiveTripVariancePctHelper,
            hintText: '12',
            minValue: '0',
            maxValue: '1000',
          ),
        ],
      ),
      _SettingsSection(
        title: l10n.operationalMonitoringSettingsSectionPostDropoffTitle,
        description: l10n.operationalMonitoringSettingsSectionPostDropoffBody,
        fields: <_SettingsField>[
          _SettingsField(
            id: _FieldId.dropoffWaitingRadiusMeters,
            label: l10n.operationalMonitoringSettingsDropoffRadiusLabel,
            helperText: l10n.operationalMonitoringSettingsDropoffRadiusHelper,
            hintText: '250',
            minValue: '1',
            maxValue: '5000',
          ),
          _SettingsField(
            id: _FieldId.postDropoffGracePeriodMinutes,
            label: l10n.operationalMonitoringSettingsPostDropoffGraceLabel,
            helperText:
                l10n.operationalMonitoringSettingsPostDropoffGraceHelper,
            hintText: '8',
            minValue: '0',
            maxValue: '1440',
          ),
          _SettingsField(
            id: _FieldId.postDropoffLocalMovementAllowanceKm,
            label:
                l10n.operationalMonitoringSettingsPostDropoffAllowanceKmLabel,
            helperText:
                l10n.operationalMonitoringSettingsPostDropoffAllowanceKmHelper,
            hintText: '0,5',
            minValue: '0',
            maxValue: '100',
          ),
          _SettingsField(
            id: _FieldId.postDropoffVarianceToleranceKm,
            label: l10n.operationalMonitoringSettingsPostDropoffVarianceKmLabel,
            helperText:
                l10n.operationalMonitoringSettingsPostDropoffVarianceKmHelper,
            hintText: '0,8',
            minValue: '0',
            maxValue: '100',
          ),
          _SettingsField(
            id: _FieldId.postDropoffVarianceTolerancePct,
            label:
                l10n.operationalMonitoringSettingsPostDropoffVariancePctLabel,
            helperText:
                l10n.operationalMonitoringSettingsPostDropoffVariancePctHelper,
            hintText: '18',
            minValue: '0',
            maxValue: '1000',
          ),
        ],
      ),
      _SettingsSection(
        title: l10n.operationalMonitoringSettingsSectionNoTripTitle,
        description: l10n.operationalMonitoringSettingsSectionNoTripBody,
        fields: <_SettingsField>[
          _SettingsField(
            id: _FieldId.noTripLocalMovementAllowanceKm,
            label: l10n.operationalMonitoringSettingsNoTripAllowanceKmLabel,
            helperText:
                l10n.operationalMonitoringSettingsNoTripAllowanceKmHelper,
            hintText: '1',
            minValue: '0',
            maxValue: '100',
          ),
          _SettingsField(
            id: _FieldId.noTripMovementGracePeriodMinutes,
            label: l10n.operationalMonitoringSettingsNoTripGraceLabel,
            helperText: l10n.operationalMonitoringSettingsNoTripGraceHelper,
            hintText: '10',
            minValue: '0',
            maxValue: '1440',
          ),
          _SettingsField(
            id: _FieldId.nextAssignmentSuppressionLookaheadMinutes,
            label:
                l10n.operationalMonitoringSettingsNextAssignmentLookaheadLabel,
            helperText:
                l10n.operationalMonitoringSettingsNextAssignmentLookaheadHelper,
            hintText: '30',
            minValue: '0',
            maxValue: '1440',
          ),
        ],
      ),
      _SettingsSection(
        title: l10n.operationalMonitoringSettingsSectionTelemetryTitle,
        description: l10n.operationalMonitoringSettingsSectionTelemetryBody,
        fields: <_SettingsField>[
          _SettingsField(
            id: _FieldId.staleTelemetryThresholdSeconds,
            label: l10n.operationalMonitoringSettingsStaleTelemetryLabel,
            helperText: l10n.operationalMonitoringSettingsStaleTelemetryHelper,
            hintText: '180',
            minValue: '1',
            maxValue: '7200',
          ),
          _SettingsField(
            id: _FieldId.incidentClearanceThresholdSeconds,
            label: l10n.operationalMonitoringSettingsIncidentClearanceLabel,
            helperText:
                l10n.operationalMonitoringSettingsIncidentClearanceHelper,
            hintText: '180',
            minValue: '1',
            maxValue: '7200',
          ),
          _SettingsField(
            id: _FieldId.replaySampleMinDistanceMeters,
            label: l10n.operationalMonitoringSettingsReplayDistanceLabel,
            helperText: l10n.operationalMonitoringSettingsReplayDistanceHelper,
            hintText: '75',
            minValue: '0',
            maxValue: '5000',
          ),
          _SettingsField(
            id: _FieldId.replaySampleMinIntervalSeconds,
            label: l10n.operationalMonitoringSettingsReplayIntervalLabel,
            helperText: l10n.operationalMonitoringSettingsReplayIntervalHelper,
            hintText: '30',
            minValue: '0',
            maxValue: '3600',
          ),
        ],
      ),
      _SettingsSection(
        title: l10n.operationalMonitoringSettingsSectionApprovalsTitle,
        description: l10n.operationalMonitoringSettingsSectionApprovalsBody,
        fields: <_SettingsField>[
          _SettingsField(
            id: _FieldId.approvalDestinationArrivalRadiusMeters,
            label: l10n.operationalMonitoringSettingsApprovalRadiusLabel,
            helperText: l10n.operationalMonitoringSettingsApprovalRadiusHelper,
            hintText: '300',
            minValue: '1',
            maxValue: '5000',
          ),
        ],
      ),
    ];
  }

  String _buildConfigMetadata(
    AppLocalizations l10n,
    OperationalMonitoringConfig config,
    String? updatedByLabel,
  ) {
    final updatedAt = config.updatedAt;
    final updatedBy = updatedByLabel?.trim();
    if (updatedAt == null || updatedBy == null || updatedBy.isEmpty) {
      return l10n.operationalMonitoringSettingsLastUpdatedUnknown;
    }
    final date = updatedAt.toLocal();
    final dateLabel =
        '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year.toString().padLeft(4, '0')} '
        '${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}';
    return l10n.operationalMonitoringSettingsLastUpdated(dateLabel, updatedBy);
  }

  TextEditingController _controllerFor(String id) {
    return _controllers.putIfAbsent(id, TextEditingController.new);
  }

  GlobalKey<FormFieldState<String>> _fieldKeyFor(String id) {
    return _fieldKeys.putIfAbsent(id, GlobalKey<FormFieldState<String>>.new);
  }

  FocusNode _focusNodeFor(String id) {
    return _focusNodes.putIfAbsent(id, FocusNode.new);
  }

  List<FormFieldFocusTarget> _buildFocusTargets() {
    final targets = <FormFieldFocusTarget>[];
    for (final section in _buildSections(AppLocalizations.of(context))) {
      for (final field in section.fields) {
        targets.add(
          FormFieldFocusTarget(
            fieldKey: _fieldKeyFor(field.id),
            focusNode: _focusNodeFor(field.id),
          ),
        );
      }
    }
    return targets;
  }

  double _readDouble(String id) {
    return AppValidators.parseDouble(
          _controllerFor(id).text,
          requirePositive: false,
        ) ??
        0;
  }

  String? _validateNumericField({
    required String? value,
    required String minValue,
    required String maxValue,
    required String requiredMessage,
    required String invalidMessage,
    required String outOfRangeMessage,
  }) {
    final trimmed = (value ?? '').trim();
    if (trimmed.isEmpty) {
      return requiredMessage;
    }
    final parsed = AppValidators.parseDouble(trimmed, requirePositive: false);
    final min = double.tryParse(minValue.replaceAll(',', '.'));
    final max = double.tryParse(maxValue.replaceAll(',', '.'));
    if (parsed == null || min == null || max == null) {
      return invalidMessage;
    }
    if (parsed < min || parsed > max) {
      return outOfRangeMessage;
    }
    return null;
  }

  String _formatNumber(double value) {
    final formatted = value == value.roundToDouble()
        ? value.toStringAsFixed(0)
        : value
              .toStringAsFixed(3)
              .replaceFirst(RegExp(r'0+$'), '')
              .replaceFirst(RegExp(r'\.$'), '');
    return formatted.replaceAll('.', ',');
  }

  Widget _buildFieldCard(BuildContext context, _SettingsField field) {
    final l10n = AppLocalizations.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.s12),
      padding: const EdgeInsets.all(AppSpacing.s16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.s12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Text(field.label, style: AppTypography.body),
              ),
              IconButton(
                tooltip: field.label,
                visualDensity: VisualDensity.compact,
                onPressed: () => _showFieldInfoSheet(context, field),
                icon: const Icon(Icons.info_outline),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s4),
          Text(
            '${field.minValue} - ${field.maxValue}',
            style: AppTypography.caption,
          ),
          const SizedBox(height: AppSpacing.s12),
          TextFormField(
            key: _fieldKeyFor(field.id),
            focusNode: _focusNodeFor(field.id),
            controller: _controllerFor(field.id),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textInputAction: TextInputAction.next,
            inputFormatters: <TextInputFormatter>[
              AppInputFormatters.decimalLocalized(maxDecimalDigits: 3),
            ],
            decoration: InputDecoration(
              hintText: field.hintText,
            ),
            validator: (value) => _validateNumericField(
              value: value,
              minValue: field.minValue,
              maxValue: field.maxValue,
              requiredMessage:
                  l10n.operationalMonitoringSettingsValidationRequired,
              invalidMessage:
                  l10n.operationalMonitoringSettingsValidationInvalid,
              outOfRangeMessage:
                  l10n.operationalMonitoringSettingsValidationOutOfRange,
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
        ],
      ),
    );
  }

  Future<void> _showFieldInfoSheet(
    BuildContext context,
    _SettingsField field,
  ) {
    developer.log(
      'A abrir ajuda contextual do parâmetro ${field.id}.',
      name: 'OperationalMonitoringSettingsScreen',
    );
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.s24,
              0,
              AppSpacing.s24,
              AppSpacing.s24,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(field.label, style: AppTypography.title),
                const SizedBox(height: AppSpacing.s12),
                Text(field.helperText, style: AppTypography.body),
                const SizedBox(height: AppSpacing.s12),
                Text(
                  'Intervalo permitido: ${field.minValue} a ${field.maxValue}',
                  style: AppTypography.caption,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ConfigurationOverviewCard extends StatelessWidget {
  const _ConfigurationOverviewCard({
    required this.metadataLabel,
    required this.isMissingConfig,
    required this.config,
  });

  final String metadataLabel;
  final bool isMissingConfig;
  final OperationalMonitoringConfig? config;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hasBaseGeofence = config?.hasBaseGeofence ?? false;
    final serviceGeofenceCount = config?.serviceGeofenceCount ?? 0;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.s12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            isMissingConfig
                ? l10n.operationalMonitoringSettingsMissingConfigWarning
                : metadataLabel,
            style:
                (isMissingConfig
                        ? AppTypography.bodySmall
                        : AppTypography.caption)
                    .copyWith(
                      color: isMissingConfig
                          ? Theme.of(context).colorScheme.error
                          : null,
                    ),
          ),
          const SizedBox(height: AppSpacing.s16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: _OverviewMetric(
                  label: l10n.operationalMonitoringSettingsGeofenceTitle,
                  value: l10n.operationalMonitoringSettingsBaseGeofenceStatus(
                    hasBaseGeofence
                        ? l10n.operationalMonitoringSettingsConfiguredLabel
                        : l10n.operationalMonitoringSettingsNotConfiguredLabel,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: _OverviewMetric(
                  label: l10n
                      .operationalMonitoringSettingsServiceGeofencesStatus(
                        serviceGeofenceCount,
                      ),
                  value: serviceGeofenceCount.toString(),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s8),
          Text(
            l10n.operationalMonitoringSettingsGeofenceBody,
            style: AppTypography.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _OverviewMetric extends StatelessWidget {
  const _OverviewMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppSpacing.s12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(label, style: AppTypography.caption),
          const SizedBox(height: AppSpacing.s6),
          Text(value, style: AppTypography.bodySmall),
        ],
      ),
    );
  }
}

class _SettingsSectionCard extends StatelessWidget {
  const _SettingsSectionCard({
    required this.section,
    required this.buildField,
  });

  final _SettingsSection section;
  final Widget Function(_SettingsField field) buildField;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.s12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            section.title,
            style: AppTypography.title,
          ),
          const SizedBox(height: AppSpacing.s8),
          Text(
            section.description,
            style: AppTypography.bodySmall,
          ),
          const SizedBox(height: AppSpacing.s12),
          for (final field in section.fields) buildField(field),
        ],
      ),
    );
  }
}

class _SettingsSection {
  const _SettingsSection({
    required this.title,
    required this.description,
    required this.fields,
  });

  final String title;
  final String description;
  final List<_SettingsField> fields;
}

class _SettingsField {
  const _SettingsField({
    required this.id,
    required this.label,
    required this.helperText,
    required this.hintText,
    required this.minValue,
    required this.maxValue,
  });

  final String id;
  final String label;
  final String helperText;
  final String hintText;
  final String minValue;
  final String maxValue;
}

class _FieldId {
  static const String dropoffWaitingRadiusMeters = 'dropoffWaitingRadiusMeters';
  static const String postDropoffGracePeriodMinutes =
      'postDropoffGracePeriodMinutes';
  static const String routeDeviationCorridorMeters =
      'routeDeviationCorridorMeters';
  static const String sustainedDeviationThresholdSeconds =
      'sustainedDeviationThresholdSeconds';
  static const String activeTripVarianceToleranceKm =
      'activeTripVarianceToleranceKm';
  static const String activeTripVarianceTolerancePct =
      'activeTripVarianceTolerancePct';
  static const String postDropoffLocalMovementAllowanceKm =
      'postDropoffLocalMovementAllowanceKm';
  static const String postDropoffVarianceToleranceKm =
      'postDropoffVarianceToleranceKm';
  static const String postDropoffVarianceTolerancePct =
      'postDropoffVarianceTolerancePct';
  static const String noTripLocalMovementAllowanceKm =
      'noTripLocalMovementAllowanceKm';
  static const String noTripMovementGracePeriodMinutes =
      'noTripMovementGracePeriodMinutes';
  static const String nextAssignmentSuppressionLookaheadMinutes =
      'nextAssignmentSuppressionLookaheadMinutes';
  static const String staleTelemetryThresholdSeconds =
      'staleTelemetryThresholdSeconds';
  static const String incidentClearanceThresholdSeconds =
      'incidentClearanceThresholdSeconds';
  static const String replaySampleMinDistanceMeters =
      'replaySampleMinDistanceMeters';
  static const String replaySampleMinIntervalSeconds =
      'replaySampleMinIntervalSeconds';
  static const String approvalDestinationArrivalRadiusMeters =
      'approvalDestinationArrivalRadiusMeters';
}
