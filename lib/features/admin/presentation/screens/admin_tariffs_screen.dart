import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../app/ui/components/app_button.dart';
import '../../../../app/presentation/widgets/settings_action_button.dart';
import '../../../../core/domain/services/day_minute_overlap_detector.dart';
import '../../../../core/presentation/validators/app_input_formatters.dart';
import '../../../../core/presentation/validators/app_validators.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../core/domain/value_objects/money.dart';
import '../../../pricing/domain/entities/tariff.dart';
import '../../../pricing/domain/entities/tariff_distance_tier.dart';
import '../../../pricing/domain/entities/tariff_multiplier_rule.dart';
import '../../../pricing/domain/entities/tariff_penalty_fees.dart';
import '../../../../app/presentation/providers/display_currency_controller.dart';
import '../../../../core/services/currency_formatter.dart';
import '../formatters/admin_tariff_distance_tier_draft_parser.dart';
import '../formatters/admin_tariff_money_codec.dart';
import '../formatters/admin_tariff_money_input_formatter.dart';
import '../models/tariff_time_range_period_draft.dart';
import '../providers/admin_tariff_controller.dart';
import '../providers/admin_tariff_state.dart';

class AdminTariffsScreen extends ConsumerStatefulWidget {
  const AdminTariffsScreen({super.key});

  @override
  ConsumerState<AdminTariffsScreen> createState() {
    return _AdminTariffsScreenState();
  }
}

class _AdminTariffsScreenState extends ConsumerState<AdminTariffsScreen> {
  static const _maxDistanceTiers = 5;
  static const _maxTimeRangePeriods = 5;
  static const _minMultiplier = 0.5;
  static const _maxMultiplier = 3.0;

  late final TextEditingController _baseController;
  late final TextEditingController _perMinController;
  late final TextEditingController _perWaitMinController;
  late final TextEditingController _extensionPerMinController;
  late final TextEditingController _lateCancellationController;
  late final TextEditingController _noShowController;
  late final List<TextEditingController> _distanceTierEndControllers;
  late final List<TextEditingController> _distanceTierPerKmControllers;
  late final TextEditingController _dayMultiplierController;
  late final TextEditingController _holidayMultiplierController;

  int _distanceTierCount = 1;
  int _timeRangeDraftCounter = 0;
  bool _initialized = false;
  bool _dayMultiplierEnabled = false;
  bool _timeMultiplierEnabled = false;
  bool _holidayMultiplierEnabled = false;
  final Set<int> _selectedWeekdays = <int>{};
  final DayMinuteOverlapDetector _dayMinuteOverlapDetector =
      const DayMinuteOverlapDetector();
  final AdminTariffMoneyCodec _moneyCodec = const AdminTariffMoneyCodec();
  final AdminTariffDistanceTierDraftParser _distanceTierDraftParser =
      const AdminTariffDistanceTierDraftParser();
  final List<TariffTimeRangePeriodDraft> _timeRangePeriods =
      <TariffTimeRangePeriodDraft>[];
  List<DateTime> _holidayDates = <DateTime>[];
  CurrencyCode? _tariffCurrency;
  bool _hasTariffCurrencyMismatch = false;

  @override
  void initState() {
    super.initState();
    _baseController = TextEditingController();
    _perMinController = TextEditingController();
    _perWaitMinController = TextEditingController();
    _extensionPerMinController = TextEditingController();
    _lateCancellationController = TextEditingController();
    _noShowController = TextEditingController();
    _distanceTierEndControllers = List<TextEditingController>.generate(
      _maxDistanceTiers - 1,
      (_) => TextEditingController(),
    );
    _distanceTierPerKmControllers = List<TextEditingController>.generate(
      _maxDistanceTiers,
      (_) => TextEditingController(),
    );
    _dayMultiplierController = TextEditingController();
    _holidayMultiplierController = TextEditingController();
  }

  @override
  void dispose() {
    _baseController.dispose();
    _perMinController.dispose();
    _perWaitMinController.dispose();
    _extensionPerMinController.dispose();
    _lateCancellationController.dispose();
    _noShowController.dispose();
    for (final controller in _distanceTierEndControllers) {
      controller.dispose();
    }
    for (final controller in _distanceTierPerKmControllers) {
      controller.dispose();
    }
    _dayMultiplierController.dispose();
    for (final draft in _timeRangePeriods) {
      draft.dispose();
    }
    _holidayMultiplierController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(adminTariffControllerProvider);
    final editingCurrency = _resolveEditingCurrency(ref);

    ref.listen<AdminTariffState>(adminTariffControllerProvider, (
      previous,
      next,
    ) {
      if (previous?.status == next.status) {
        return;
      }
      if (next.status == AdminTariffStatus.success) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.adminTariffsSaveSuccess)));
        ref.read(adminTariffControllerProvider.notifier).resetStatus();
      }
      if (next.status == AdminTariffStatus.error &&
          next.errorMessage == 'save_failed') {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.adminTariffsSaveError)));
        ref.read(adminTariffControllerProvider.notifier).resetStatus();
      }
    });

    if (!_initialized && state.tariff != null) {
      _populateForm(state.tariff!, editingCurrency);
      _initialized = true;
    }
    _syncEditingCurrency(editingCurrency);
    final distanceTierDraftEvaluation = _distanceTierDraftParser.evaluate(
      tierCount: _distanceTierCount,
      endKmValues: _distanceTierEndControllers
          .map((controller) => controller.text)
          .toList(growable: false),
      perKmValues: _distanceTierPerKmControllers
          .map((controller) => controller.text)
          .toList(growable: false),
      currency: editingCurrency,
      locale: _moneyLocaleTag(),
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l10n.adminTariffsTitle),
        actions: [SettingsActionButton(tooltip: l10n.settingsAction)],
      ),
      body: SafeArea(
        child: state.isLoading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.s24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.adminTariffsTitle, style: AppTypography.headline),
                    const SizedBox(height: AppSpacing.s8),
                    Text(
                      l10n.adminTariffsDescription,
                      style: AppTypography.body,
                    ),
                    if (state.status == AdminTariffStatus.error &&
                        state.errorMessage == 'load_failed')
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.s16),
                        child: Text(
                          l10n.adminTariffsLoadError,
                          style: AppTypography.body.copyWith(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ),
                    if (_hasTariffCurrencyMismatch)
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.s16),
                        child: Text(
                          l10n.adminTariffsCurrencyMismatchError,
                          style: AppTypography.body.copyWith(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ),
                    const SizedBox(height: AppSpacing.s24),
                    _SectionHeader(
                      title: l10n.adminTariffsBaseSectionTitle,
                      description: l10n.adminTariffsBaseSectionDescription,
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    _moneyField(
                      controller: _baseController,
                      label: l10n.adminTariffsBaseFeeLabel,
                      currency: editingCurrency,
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    _SectionHeader(
                      title: l10n.adminTariffsDistanceTiersSectionTitle,
                      description:
                          l10n.adminTariffsDistanceTiersSectionDescription,
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    DropdownButtonFormField<int>(
                      initialValue: _distanceTierCount,
                      decoration: _inputDecoration(
                        l10n.adminTariffsDistanceTierCountLabel,
                      ),
                      items: List<DropdownMenuItem<int>>.generate(
                        _maxDistanceTiers,
                        (index) => DropdownMenuItem(
                          value: index + 1,
                          child: Text((index + 1).toString()),
                        ),
                      ),
                      onChanged: (value) {
                        if (value == null) {
                          return;
                        }
                        setState(() {
                          _distanceTierCount = value;
                        });
                      },
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    ...List<Widget>.generate(_distanceTierCount, (index) {
                      final tierDraft =
                          distanceTierDraftEvaluation.drafts[index];
                      final isLastTier = tierDraft.isLastTier;
                      final isTierLocked = !tierDraft.isUnlocked;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.s16),
                        child: _DistanceTierCard(
                          title: l10n.adminTariffsDistanceTierLabel(index + 1),
                          startLabel: _formatTierStartLabel(
                            l10n: l10n,
                            startMeters: tierDraft.startMetersInclusive,
                            isLastTier: isLastTier,
                          ),
                          isLocked: isTierLocked,
                          lockedNote: isTierLocked
                              ? l10n.adminTariffsDistanceTierLockedNote
                              : null,
                          lockedReason: isTierLocked
                              ? _buildTierBlockingReason(
                                  l10n: l10n,
                                  issues: tierDraft.blockingIssues,
                                )
                              : null,
                          blockedSemanticsLabel:
                              l10n.adminTariffsDistanceTierLockedSemantics,
                          onLockedTap: isTierLocked
                              ? () => _handleLockedDistanceTierTap(
                                  index: index,
                                  issues: tierDraft.blockingIssues,
                                )
                              : null,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (!isLastTier) ...[
                                _decimalField(
                                  controller:
                                      _distanceTierEndControllers[index],
                                  label:
                                      l10n.adminTariffsDistanceTierEndKmLabel,
                                  enabled: !isTierLocked,
                                  onChanged: (_) => setState(() {}),
                                ),
                              ],
                              const SizedBox(height: AppSpacing.s12),
                              _moneyField(
                                controller:
                                    _distanceTierPerKmControllers[index],
                                label: l10n.adminTariffsPerKmFeeLabel,
                                currency: editingCurrency,
                                enabled: !isTierLocked,
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                    const SizedBox(height: AppSpacing.s8),
                    _moneyField(
                      controller: _perMinController,
                      label: l10n.adminTariffsPerMinFeeLabel,
                      currency: editingCurrency,
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    _moneyField(
                      controller: _perWaitMinController,
                      label: l10n.adminTariffsPerWaitMinFeeLabel,
                      currency: editingCurrency,
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    _moneyField(
                      controller: _extensionPerMinController,
                      label: 'Preço por minuto da extensão',
                      currency: editingCurrency,
                    ),
                    const SizedBox(height: AppSpacing.s24),
                    _SectionHeader(
                      title: l10n.adminTariffsPenaltySectionTitle,
                      description: l10n.adminTariffsPenaltySectionDescription,
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    _moneyField(
                      controller: _lateCancellationController,
                      label: l10n.adminTariffsPenaltyLateCancellationLabel,
                      currency: editingCurrency,
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    _moneyField(
                      controller: _noShowController,
                      label: l10n.adminTariffsPenaltyNoShowLabel,
                      currency: editingCurrency,
                    ),
                    const SizedBox(height: AppSpacing.s24),
                    _SectionHeader(
                      title: l10n.adminTariffsMultiplierSectionTitle,
                      description:
                          l10n.adminTariffsMultiplierSectionDescription,
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    _MultiplierCard(
                      title: l10n.adminTariffsDayOfWeekMultiplierTitle,
                      enabled: _dayMultiplierEnabled,
                      onToggle: (value) {
                        setState(() {
                          _dayMultiplierEnabled = value;
                        });
                      },
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: AppSpacing.s8,
                            runSpacing: AppSpacing.s8,
                            children: _weekdayOptions()
                                .map(
                                  (option) => FilterChip(
                                    label: Text(option.label),
                                    selected: _selectedWeekdays.contains(
                                      option.weekday,
                                    ),
                                    onSelected: _dayMultiplierEnabled
                                        ? (selected) {
                                            setState(() {
                                              if (selected) {
                                                _selectedWeekdays.add(
                                                  option.weekday,
                                                );
                                              } else {
                                                _selectedWeekdays.remove(
                                                  option.weekday,
                                                );
                                              }
                                            });
                                          }
                                        : null,
                                  ),
                                )
                                .toList(),
                          ),
                          const SizedBox(height: AppSpacing.s16),
                          _decimalField(
                            controller: _dayMultiplierController,
                            label: l10n.adminTariffsDayOfWeekMultiplierLabel,
                            enabled: _dayMultiplierEnabled,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    _MultiplierCard(
                      title: l10n.adminTariffsTimeRangeMultiplierTitle,
                      enabled: _timeMultiplierEnabled,
                      onToggle: (value) {
                        setState(() {
                          _timeMultiplierEnabled = value;
                        });
                      },
                      child: _TimeRangePeriodList(
                        periods: _timeRangePeriods,
                        isEnabled: _timeMultiplierEnabled,
                        onAdd: _timeMultiplierEnabled
                            ? _addTimeRangePeriod
                            : null,
                        onRemove: _timeMultiplierEnabled
                            ? _removeTimeRangePeriod
                            : null,
                        onSelectStart: _timeMultiplierEnabled
                            ? _selectTimeRangeStart
                            : null,
                        onSelectEnd: _timeMultiplierEnabled
                            ? _selectTimeRangeEnd
                            : null,
                        labels: _TimeRangePeriodLabels(
                          emptyState: l10n.adminTariffsTimeRangeEmpty,
                          addAction: l10n.adminTariffsTimeRangeAddPeriod,
                          removeAction: l10n.adminTariffsTimeRangeRemovePeriod,
                          periodLabelBuilder:
                              l10n.adminTariffsTimeRangePeriodLabel,
                          startLabel: l10n.adminTariffsTimeRangeStartLabel,
                          endLabel: l10n.adminTariffsTimeRangeEndLabel,
                          multiplierLabel:
                              l10n.adminTariffsTimeRangeMultiplierLabel,
                        ),
                        maxReached:
                            _timeRangePeriods.length >= _maxTimeRangePeriods,
                        maxReachedLabel:
                            l10n.adminTariffsTimeRangeMaxPeriodsError,
                        legacyOverflowLabel:
                            _timeRangePeriods.length > _maxTimeRangePeriods
                            ? l10n.adminTariffsTimeRangeLegacyOverflowError(
                                _maxTimeRangePeriods,
                              )
                            : null,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    _MultiplierCard(
                      title: l10n.adminTariffsHolidayMultiplierTitle,
                      enabled: _holidayMultiplierEnabled,
                      onToggle: (value) {
                        setState(() {
                          _holidayMultiplierEnabled = value;
                        });
                      },
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _HolidayList(
                            dates: _holidayDates,
                            enabled: _holidayMultiplierEnabled,
                            onAdd: _holidayMultiplierEnabled
                                ? _addHolidayDate
                                : null,
                            onRemove: _holidayMultiplierEnabled
                                ? _removeHolidayDate
                                : null,
                          ),
                          const SizedBox(height: AppSpacing.s16),
                          _decimalField(
                            controller: _holidayMultiplierController,
                            label: l10n.adminTariffsHolidayMultiplierLabel,
                            enabled: _holidayMultiplierEnabled,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s32),
                    AppPrimaryButton(
                      label: l10n.adminTariffsSaveAction,
                      onPressed: state.isSaving
                          ? null
                          : () => _handleSave(state.tariff),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _moneyField({
    required TextEditingController controller,
    required String label,
    required CurrencyCode? currency,
    bool enabled = true,
  }) {
    final locale = _moneyLocaleTag();
    final resolvedCurrency = currency ?? CurrencyCode.eur;
    final eurHint = _buildEurEquivalentHint(
      raw: controller.text,
      sourceCurrency: resolvedCurrency,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: controller,
          enabled: enabled,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: <TextInputFormatter>[
            AdminTariffMoneyInputFormatter(
              codec: _moneyCodec,
              currency: resolvedCurrency,
              locale: locale,
            ),
          ],
          decoration: _inputDecoration(label),
          onChanged: enabled ? (_) => setState(() {}) : null,
        ),
        if (eurHint != null) ...[
          const SizedBox(height: AppSpacing.s8),
          Text(eurHint, style: AppTypography.caption),
        ],
      ],
    );
  }

  Widget _decimalField({
    required TextEditingController controller,
    required String label,
    required bool enabled,
    ValueChanged<String>? onChanged,
  }) {
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [
        AppInputFormatters.decimalLocalized(maxDecimalDigits: 2),
      ],
      decoration: _inputDecoration(label),
      enabled: enabled,
      onChanged: enabled ? onChanged : null,
    );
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

  void _populateForm(Tariff tariff, CurrencyCode editingCurrency) {
    final locale = _moneyLocaleTag();
    _hasTariffCurrencyMismatch = false;
    _tariffCurrency = editingCurrency;
    developer.log(
      'Moeda efetiva de edição do tarifário: ${_tariffCurrency!.code}.',
      name: 'AdminTariffsScreen',
    );

    _dayMultiplierEnabled = false;
    _timeMultiplierEnabled = false;
    _holidayMultiplierEnabled = false;
    _selectedWeekdays.clear();
    _dayMultiplierController.clear();
    _disposeTimeRangePeriods();
    _holidayMultiplierController.clear();
    _holidayDates = <DateTime>[];

    _baseController.text = _moneyCodec.formatMinor(
      amountMinor: _convertMinor(
        amountMinor: tariff.baseMinor,
        fromCurrency: tariff.base.currency,
        toCurrency: editingCurrency,
      ),
      currency: editingCurrency,
      locale: locale,
    );
    _perMinController.text = _moneyCodec.formatMinor(
      amountMinor: _convertMinor(
        amountMinor: tariff.perMinuteMinor,
        fromCurrency: tariff.perMinute.currency,
        toCurrency: editingCurrency,
      ),
      currency: editingCurrency,
      locale: locale,
    );
    _perWaitMinController.text = _moneyCodec.formatMinor(
      amountMinor: _convertMinor(
        amountMinor: tariff.perWaitMinuteMinor,
        fromCurrency: tariff.perWaitMinute.currency,
        toCurrency: editingCurrency,
      ),
      currency: editingCurrency,
      locale: locale,
    );
    _extensionPerMinController.text = _moneyCodec.formatMinor(
      amountMinor: _convertMinor(
        amountMinor: tariff.extensionPerMinuteMinor,
        fromCurrency: tariff.extensionPerMinute.currency,
        toCurrency: editingCurrency,
      ),
      currency: editingCurrency,
      locale: locale,
    );
    _lateCancellationController.text = _moneyCodec.formatMinor(
      amountMinor: _convertMinor(
        amountMinor: tariff.penaltyFees.lateCancellationMinor,
        fromCurrency: tariff.penaltyFees.lateCancellation.currency,
        toCurrency: editingCurrency,
      ),
      currency: editingCurrency,
      locale: locale,
    );
    _noShowController.text = _moneyCodec.formatMinor(
      amountMinor: _convertMinor(
        amountMinor: tariff.penaltyFees.noShowMinor,
        fromCurrency: tariff.penaltyFees.noShow.currency,
        toCurrency: editingCurrency,
      ),
      currency: editingCurrency,
      locale: locale,
    );
    for (final controller in _distanceTierEndControllers) {
      controller.clear();
    }
    for (final controller in _distanceTierPerKmControllers) {
      controller.clear();
    }
    final tiers = tariff.resolvedDistanceTiers;
    _distanceTierCount = tiers.length.clamp(1, _maxDistanceTiers);
    for (var index = 0; index < _distanceTierCount; index++) {
      final tier = tiers[index];
      _distanceTierPerKmControllers[index].text = _moneyCodec.formatMinor(
        amountMinor: _convertMinor(
          amountMinor: tier.perKm.amountMinor,
          fromCurrency: tier.perKm.currency,
          toCurrency: editingCurrency,
        ),
        currency: editingCurrency,
        locale: locale,
      );
      if (index < _distanceTierCount - 1 && tier.endMetersExclusive != null) {
        _distanceTierEndControllers[index].text =
            (tier.endMetersExclusive! / 1000).toStringAsFixed(3);
      }
    }
    final dayRule = _firstRuleOfType(tariff, TariffMultiplierType.dayOfWeek);
    if (dayRule != null) {
      _dayMultiplierEnabled = true;
      _selectedWeekdays
        ..clear()
        ..addAll(dayRule.daysOfWeek);
      _dayMultiplierController.text = dayRule.multiplier.toString();
    }
    final timeRules = _rulesOfType(
      tariff,
      TariffMultiplierType.timeRange,
    ).where((rule) => rule.timeRange != null).toList(growable: false);
    if (timeRules.isNotEmpty) {
      _timeMultiplierEnabled = true;
      for (final rule in timeRules) {
        _timeRangePeriods.add(
          _createTimeRangeDraft(
            sourceRuleId: rule.id,
            startMinutes: rule.timeRange!.startMinutes,
            endMinutes: rule.timeRange!.endMinutes,
            multiplier: rule.multiplier,
          ),
        );
      }
      if (_timeRangePeriods.length > _maxTimeRangePeriods) {
        developer.log(
          'Tarifário carregado com ${_timeRangePeriods.length} períodos '
          'horários. Guardar ficará bloqueado até reduzir para '
          '$_maxTimeRangePeriods.',
          name: 'AdminTariffsScreen',
        );
      }
    }
    final holidayRule = _firstRuleOfType(tariff, TariffMultiplierType.holiday);
    if (holidayRule != null) {
      _holidayMultiplierEnabled = true;
      _holidayDates = List<DateTime>.from(holidayRule.holidayDates);
      _holidayMultiplierController.text = holidayRule.multiplier.toString();
    }
  }

  TariffMultiplierRule? _firstRuleOfType(
    Tariff tariff,
    TariffMultiplierType type,
  ) {
    for (final rule in tariff.multiplierRules) {
      if (rule.type == type) {
        return rule;
      }
    }
    return null;
  }

  List<TariffMultiplierRule> _rulesOfType(
    Tariff tariff,
    TariffMultiplierType type,
  ) {
    return tariff.multiplierRules
        .where((rule) => rule.type == type)
        .toList(growable: false);
  }

  TimeOfDay _minutesToTime(int minutes) {
    final hour = minutes ~/ 60;
    final minute = minutes % 60;
    return TimeOfDay(hour: hour, minute: minute);
  }

  TariffTimeRangePeriodDraft _createTimeRangeDraft({
    String? sourceRuleId,
    int? startMinutes,
    int? endMinutes,
    double? multiplier,
  }) {
    final draft = TariffTimeRangePeriodDraft(
      localRowKey: 'time_range_${_timeRangeDraftCounter++}',
      sourceRuleId: sourceRuleId,
      multiplierController: TextEditingController(
        text: multiplier == null ? '' : multiplier.toStringAsFixed(2),
      ),
      startMinutes: startMinutes,
      endMinutes: endMinutes,
    );
    return draft;
  }

  void _disposeTimeRangePeriods() {
    for (final draft in _timeRangePeriods) {
      draft.dispose();
    }
    _timeRangePeriods.clear();
  }

  void _addTimeRangePeriod() {
    if (_timeRangePeriods.length >= _maxTimeRangePeriods) {
      developer.log(
        'Tentativa de adicionar mais de $_maxTimeRangePeriods '
        'períodos horários.',
        name: 'AdminTariffsScreen',
      );
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.adminTariffsTimeRangeMaxPeriodsError)),
      );
      return;
    }
    developer.log(
      'A adicionar período horário ao tarifário.',
      name: 'AdminTariffsScreen',
    );
    setState(() {
      _timeRangePeriods.add(_createTimeRangeDraft());
    });
  }

  void _removeTimeRangePeriod(TariffTimeRangePeriodDraft draft) {
    developer.log(
      'A remover período horário ${draft.localRowKey}.',
      name: 'AdminTariffsScreen',
    );
    setState(() {
      _timeRangePeriods.removeWhere(
        (entry) => entry.localRowKey == draft.localRowKey,
      );
      draft.dispose();
    });
  }

  Future<void> _selectTimeRangeStart(TariffTimeRangePeriodDraft draft) async {
    final selected = await showTimePicker(
      context: context,
      initialTime: draft.startMinutes == null
          ? const TimeOfDay(hour: 8, minute: 0)
          : _minutesToTime(draft.startMinutes!),
    );
    if (selected == null) {
      return;
    }
    setState(() {
      draft.startMinutes = selected.hour * 60 + selected.minute;
    });
  }

  Future<void> _selectTimeRangeEnd(TariffTimeRangePeriodDraft draft) async {
    final selected = await showTimePicker(
      context: context,
      initialTime: draft.endMinutes == null
          ? const TimeOfDay(hour: 18, minute: 0)
          : _minutesToTime(draft.endMinutes!),
    );
    if (selected == null) {
      return;
    }
    setState(() {
      draft.endMinutes = selected.hour * 60 + selected.minute;
    });
  }

  Future<void> _addHolidayDate() async {
    final selected = await showDatePicker(
      context: context,
      firstDate: DateTime(DateTime.now().year - 1),
      lastDate: DateTime(DateTime.now().year + 3),
      initialDate: DateTime.now(),
    );
    if (selected == null) {
      return;
    }
    setState(() {
      _holidayDates = <DateTime>{
        ..._holidayDates,
        DateTime(selected.year, selected.month, selected.day),
      }.toList()..sort();
    });
  }

  void _removeHolidayDate(DateTime date) {
    setState(() {
      _holidayDates = _holidayDates
          .where((entry) => entry != date)
          .toList(growable: false);
    });
  }

  void _handleSave(Tariff? currentTariff) {
    final l10n = AppLocalizations.of(context);
    final resolvedCurrency = _resolveEditingCurrency(ref);
    _syncEditingCurrency(resolvedCurrency);
    _tariffCurrency = resolvedCurrency;
    _hasTariffCurrencyMismatch = false;

    final base = _parseMoneyMinor(
      controller: _baseController,
      currency: resolvedCurrency,
      fieldName: 'base',
    );
    final perMin = _parseMoneyMinor(
      controller: _perMinController,
      currency: resolvedCurrency,
      fieldName: 'perMinute',
    );
    final perWait = _parseMoneyMinor(
      controller: _perWaitMinController,
      currency: resolvedCurrency,
      fieldName: 'perWaitMinute',
    );
    final extensionPerMinute = _parseMoneyMinor(
      controller: _extensionPerMinController,
      currency: resolvedCurrency,
      fieldName: 'extensionPerMinute',
    );
    final lateCancellation = _parseMoneyMinor(
      controller: _lateCancellationController,
      currency: resolvedCurrency,
      fieldName: 'penaltyFees.lateCancellation',
    );
    final noShow = _parseMoneyMinor(
      controller: _noShowController,
      currency: resolvedCurrency,
      fieldName: 'penaltyFees.noShow',
    );
    final distanceTierDraftEvaluation = _distanceTierDraftParser.evaluate(
      tierCount: _distanceTierCount,
      endKmValues: _distanceTierEndControllers
          .map((controller) => controller.text)
          .toList(growable: false),
      perKmValues: _distanceTierPerKmControllers
          .map((controller) => controller.text)
          .toList(growable: false),
      currency: resolvedCurrency,
      locale: _moneyLocaleTag(),
    );
    final distanceTiers = distanceTierDraftEvaluation.buildDistanceTiers(
      currency: resolvedCurrency,
    );

    if (base == null ||
        perMin == null ||
        perWait == null ||
        extensionPerMinute == null ||
        lateCancellation == null ||
        noShow == null ||
        distanceTiers == null) {
      developer.log(
        'Validação de tarifário falhou por campos em falta ou faixas inválidas.',
        name: 'AdminTariffsScreen',
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.adminTariffsMissingFieldsError)),
      );
      return;
    }

    final rules = <TariffMultiplierRule>[];

    if (_dayMultiplierEnabled && _selectedWeekdays.isNotEmpty) {
      final multiplier = _parseDouble(_dayMultiplierController.text);
      if (multiplier == null) {
        _showMultiplierError();
        return;
      }
      rules.add(
        TariffMultiplierRule(
          id: 'day_of_week',
          type: TariffMultiplierType.dayOfWeek,
          multiplier: multiplier,
          daysOfWeek: _selectedWeekdays.toList()..sort(),
        ),
      );
    }

    if (_timeMultiplierEnabled) {
      final timeRules = _buildTimeRangeRules();
      if (timeRules == null) {
        return;
      }
      rules.addAll(timeRules);
    }

    if (_holidayMultiplierEnabled && _holidayDates.isNotEmpty) {
      final multiplier = _parseDouble(_holidayMultiplierController.text);
      if (multiplier == null) {
        _showMultiplierError();
        return;
      }
      rules.add(
        TariffMultiplierRule(
          id: 'holiday',
          type: TariffMultiplierType.holiday,
          multiplier: multiplier,
          holidayDates: _holidayDates,
        ),
      );
    }

    final tariff = Tariff(
      id: currentTariff?.id ?? 'admin_default',
      base: Money(
        amountMinor: _convertMinor(
          amountMinor: base,
          fromCurrency: resolvedCurrency,
          toCurrency: CurrencyCode.eur,
        ),
        currency: CurrencyCode.eur,
      ),
      perKm: Money(
        amountMinor: _convertMinor(
          amountMinor: distanceTiers.first.perKm.amountMinor,
          fromCurrency: resolvedCurrency,
          toCurrency: CurrencyCode.eur,
        ),
        currency: CurrencyCode.eur,
      ),
      perMinute: Money(
        amountMinor: _convertMinor(
          amountMinor: perMin,
          fromCurrency: resolvedCurrency,
          toCurrency: CurrencyCode.eur,
        ),
        currency: CurrencyCode.eur,
      ),
      perWaitMinute: Money(
        amountMinor: _convertMinor(
          amountMinor: perWait,
          fromCurrency: resolvedCurrency,
          toCurrency: CurrencyCode.eur,
        ),
        currency: CurrencyCode.eur,
      ),
      extensionPerMinute: Money(
        amountMinor: _convertMinor(
          amountMinor: extensionPerMinute,
          fromCurrency: resolvedCurrency,
          toCurrency: CurrencyCode.eur,
        ),
        currency: CurrencyCode.eur,
      ),
      distanceTiers: distanceTiers
          .map(
            (tier) => TariffDistanceTier(
              startMetersInclusive: tier.startMetersInclusive,
              endMetersExclusive: tier.endMetersExclusive,
              perKm: Money(
                amountMinor: _convertMinor(
                  amountMinor: tier.perKm.amountMinor,
                  fromCurrency: resolvedCurrency,
                  toCurrency: CurrencyCode.eur,
                ),
                currency: CurrencyCode.eur,
              ),
            ),
          )
          .toList(growable: false),
      penaltyFees: TariffPenaltyFees(
        lateCancellation: Money(
          amountMinor: _convertMinor(
            amountMinor: lateCancellation,
            fromCurrency: resolvedCurrency,
            toCurrency: CurrencyCode.eur,
          ),
          currency: CurrencyCode.eur,
        ),
        noShow: Money(
          amountMinor: _convertMinor(
            amountMinor: noShow,
            fromCurrency: resolvedCurrency,
            toCurrency: CurrencyCode.eur,
          ),
          currency: CurrencyCode.eur,
        ),
      ),
      multiplierRules: rules,
      createdAt: currentTariff?.createdAt,
      updatedAt: currentTariff?.updatedAt,
    );
    developer.log(
      'Payload monetário pronto para guardar: '
      'currency=${resolvedCurrency.code}, '
      'baseMinor=$base, perMinuteMinor=$perMin, '
      'perWaitMinuteMinor=$perWait, extensionPerMinuteMinor=$extensionPerMinute, '
      'lateCancellationMinor=$lateCancellation, '
      'noShowMinor=$noShow.',
      name: 'AdminTariffsScreen',
    );
    developer.log(
      'A submeter tarifário atualizado.',
      name: 'AdminTariffsScreen',
    );
    ref.read(adminTariffControllerProvider.notifier).saveTariff(tariff);
  }

  void _handleLockedDistanceTierTap({
    required int index,
    required List<AdminTariffDistanceTierFieldIssue> issues,
  }) {
    final l10n = AppLocalizations.of(context);
    final reason = _buildTierBlockingReason(l10n: l10n, issues: issues);
    developer.log(
      'Tentativa de editar faixa ${index + 1} bloqueada. $reason',
      name: 'AdminTariffsScreen',
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.adminTariffsDistanceTierBlockedTapError)),
    );
  }

  String _buildTierBlockingReason({
    required AppLocalizations l10n,
    required List<AdminTariffDistanceTierFieldIssue> issues,
  }) {
    if (issues.isEmpty) {
      return l10n.adminTariffsDistanceTierBlockedMixed(
        l10n.adminTariffsPerKmFeeLabel,
      );
    }

    final sortedIssues = List<AdminTariffDistanceTierFieldIssue>.from(issues)
      ..sort((left, right) {
        return _fieldSortOrder(left.field).compareTo(
          _fieldSortOrder(right.field),
        );
      });
    final fields = sortedIssues
        .map((issue) => _distanceTierFieldLabel(l10n, issue.field))
        .toSet()
        .join(', ');
    final hasMissing = sortedIssues.any(
      (issue) => issue.type == AdminTariffDistanceTierFieldIssueType.missing,
    );
    final hasInvalid = sortedIssues.any(
      (issue) => issue.type == AdminTariffDistanceTierFieldIssueType.invalid,
    );

    if (hasMissing && hasInvalid) {
      return l10n.adminTariffsDistanceTierBlockedMixed(fields);
    }
    if (hasInvalid) {
      return l10n.adminTariffsDistanceTierBlockedInvalid(fields);
    }
    return sortedIssues.length == 1
        ? l10n.adminTariffsDistanceTierBlockedMissingSingle(fields)
        : l10n.adminTariffsDistanceTierBlockedMissingMultiple(fields);
  }

  int _fieldSortOrder(AdminTariffDistanceTierField field) {
    switch (field) {
      case AdminTariffDistanceTierField.endKm:
        return 0;
      case AdminTariffDistanceTierField.perKm:
        return 1;
    }
  }

  String _distanceTierFieldLabel(
    AppLocalizations l10n,
    AdminTariffDistanceTierField field,
  ) {
    switch (field) {
      case AdminTariffDistanceTierField.endKm:
        return l10n.adminTariffsDistanceTierEndKmLabel;
      case AdminTariffDistanceTierField.perKm:
        return l10n.adminTariffsPerKmFeeLabel;
    }
  }

  List<TariffMultiplierRule>? _buildTimeRangeRules() {
    final l10n = AppLocalizations.of(context);
    if (_timeRangePeriods.isEmpty) {
      developer.log(
        'Validação falhou: sem períodos horários com multiplicador ativo.',
        name: 'AdminTariffsScreen',
      );
      _showTimeRangeError(l10n.adminTariffsTimeRangeMissingPeriodsError);
      return null;
    }
    if (_timeRangePeriods.length > _maxTimeRangePeriods) {
      developer.log(
        'Validação falhou: ${_timeRangePeriods.length} períodos horários '
        'excedem o limite de $_maxTimeRangePeriods.',
        name: 'AdminTariffsScreen',
      );
      _showTimeRangeError(
        l10n.adminTariffsTimeRangeLegacyOverflowError(_maxTimeRangePeriods),
      );
      return null;
    }

    final parsedPeriods = <_ParsedTimeRangePeriod>[];
    for (final draft in _timeRangePeriods) {
      final startMinutes = draft.startMinutes;
      final endMinutes = draft.endMinutes;
      if (startMinutes == null || endMinutes == null) {
        developer.log(
          'Validação falhou: período ${draft.localRowKey} '
          'sem hora inicial/final.',
          name: 'AdminTariffsScreen',
        );
        _showTimeRangeError(l10n.adminTariffsTimeRangeInvalidPeriodError);
        return null;
      }
      final normalizedMultiplier = _normalizeMultiplier(
        _parseDouble(draft.multiplierController.text),
      );
      if (normalizedMultiplier == null) {
        developer.log(
          'Validação falhou: período ${draft.localRowKey} '
          'com multiplicador inválido.',
          name: 'AdminTariffsScreen',
        );
        _showTimeRangeError(l10n.adminTariffsTimeRangeInvalidMultiplierError);
        return null;
      }
      parsedPeriods.add(
        _ParsedTimeRangePeriod(
          draft: draft,
          startMinutes: startMinutes,
          endMinutes: endMinutes,
          multiplier: normalizedMultiplier,
        ),
      );
    }

    final overlapValidation = _dayMinuteOverlapDetector.validate(
      parsedPeriods.map(
        (period) => DayMinuteRange(
          startMinutes: period.startMinutes,
          endMinutes: period.endMinutes,
        ),
      ),
    );
    if (overlapValidation.hasOutOfBounds ||
        overlapValidation.hasZeroLengthRange) {
      developer.log(
        'Validação falhou: períodos horários inválidos '
        '(limites ou duração zero).',
        name: 'AdminTariffsScreen',
      );
      _showTimeRangeError(l10n.adminTariffsTimeRangeInvalidPeriodError);
      return null;
    }
    if (overlapValidation.hasOverlap) {
      developer.log(
        'Validação falhou: períodos horários sobrepostos.',
        name: 'AdminTariffsScreen',
      );
      _showTimeRangeError(l10n.adminTariffsTimeRangeOverlapError);
      return null;
    }

    final sortedPeriods = List<_ParsedTimeRangePeriod>.from(parsedPeriods)
      ..sort(
        (left, right) {
          final startComparison = left.startMinutes.compareTo(
            right.startMinutes,
          );
          if (startComparison != 0) {
            return startComparison;
          }
          final endComparison = left.endMinutes.compareTo(right.endMinutes);
          if (endComparison != 0) {
            return endComparison;
          }
          return left.draft.localRowKey.compareTo(right.draft.localRowKey);
        },
      );

    final reservedIds = sortedPeriods
        .map((period) => period.draft.sourceRuleId?.trim())
        .whereType<String>()
        .where((id) => id.isNotEmpty)
        .toSet();

    final rules = <TariffMultiplierRule>[];
    for (final period in sortedPeriods) {
      final existingId = period.draft.sourceRuleId?.trim();
      final resolvedId = existingId != null && existingId.isNotEmpty
          ? existingId
          : _generateTimeRangeRuleId(
              startMinutes: period.startMinutes,
              endMinutes: period.endMinutes,
              reservedIds: reservedIds,
            );
      reservedIds.add(resolvedId);
      rules.add(
        TariffMultiplierRule(
          id: resolvedId,
          type: TariffMultiplierType.timeRange,
          multiplier: period.multiplier,
          timeRange: TariffTimeRange(
            startMinutes: period.startMinutes,
            endMinutes: period.endMinutes,
          ),
        ),
      );
    }
    return rules;
  }

  String _generateTimeRangeRuleId({
    required int startMinutes,
    required int endMinutes,
    required Set<String> reservedIds,
  }) {
    final base =
        'time_range_${_formatMinutesForId(startMinutes)}_'
        '${_formatMinutesForId(endMinutes)}';
    var candidate = base;
    var suffix = 2;
    while (reservedIds.contains(candidate)) {
      candidate = '${base}_$suffix';
      suffix++;
    }
    return candidate;
  }

  String _formatMinutesForId(int minutes) {
    final hour = (minutes ~/ 60).toString().padLeft(2, '0');
    final minute = (minutes % 60).toString().padLeft(2, '0');
    return '$hour$minute';
  }

  double? _normalizeMultiplier(double? value) {
    if (value == null || !value.isFinite || value.isNaN) {
      return null;
    }
    final normalized = double.parse(value.toStringAsFixed(2));
    if (normalized < _minMultiplier || normalized > _maxMultiplier) {
      return null;
    }
    return normalized;
  }

  String _formatTierStartLabel({
    required AppLocalizations l10n,
    required int startMeters,
    required bool isLastTier,
  }) {
    final startKm = NumberFormat.decimalPatternDigits(
      locale: l10n.localeName,
      decimalDigits: 3,
    ).format(startMeters / 1000);
    if (isLastTier) {
      return l10n.adminTariffsDistanceTierOpenRange(startKm);
    }
    return l10n.adminTariffsDistanceTierStartHint(startKm);
  }

  void _syncEditingCurrency(CurrencyCode editingCurrency) {
    final previousCurrency = _tariffCurrency;
    if (previousCurrency == null) {
      _tariffCurrency = editingCurrency;
      return;
    }
    if (previousCurrency == editingCurrency) {
      return;
    }
    developer.log(
      'Moeda de edição alterada de ${previousCurrency.code} '
      'para ${editingCurrency.code}. '
      'A reconverter os valores monetários do rascunho do tarifário.',
      name: 'AdminTariffsScreen',
    );
    final locale = _moneyLocaleTag();
    _reformatMonetaryDraftController(
      controller: _baseController,
      fieldName: 'base',
      previousCurrency: previousCurrency,
      nextCurrency: editingCurrency,
      locale: locale,
    );
    _reformatMonetaryDraftController(
      controller: _perMinController,
      fieldName: 'perMinute',
      previousCurrency: previousCurrency,
      nextCurrency: editingCurrency,
      locale: locale,
    );
    _reformatMonetaryDraftController(
      controller: _perWaitMinController,
      fieldName: 'perWaitMinute',
      previousCurrency: previousCurrency,
      nextCurrency: editingCurrency,
      locale: locale,
    );
    _reformatMonetaryDraftController(
      controller: _extensionPerMinController,
      fieldName: 'extensionPerMinute',
      previousCurrency: previousCurrency,
      nextCurrency: editingCurrency,
      locale: locale,
    );
    _reformatMonetaryDraftController(
      controller: _lateCancellationController,
      fieldName: 'penaltyFees.lateCancellation',
      previousCurrency: previousCurrency,
      nextCurrency: editingCurrency,
      locale: locale,
    );
    _reformatMonetaryDraftController(
      controller: _noShowController,
      fieldName: 'penaltyFees.noShow',
      previousCurrency: previousCurrency,
      nextCurrency: editingCurrency,
      locale: locale,
    );
    for (var index = 0; index < _distanceTierPerKmControllers.length; index++) {
      _reformatMonetaryDraftController(
        controller: _distanceTierPerKmControllers[index],
        fieldName: 'distanceTiers[$index].perKm',
        previousCurrency: previousCurrency,
        nextCurrency: editingCurrency,
        locale: locale,
      );
    }
    _tariffCurrency = editingCurrency;
  }

  CurrencyCode _resolveEditingCurrency(WidgetRef ref) {
    final selectedCurrency =
        ref.watch(displayCurrencyControllerProvider).valueOrNull ??
        CurrencyCode.cve;
    return euroCurrencyFormatter.resolveEffectiveDisplayCurrency(
      selectedCurrency,
    );
  }

  int _convertMinor({
    required int amountMinor,
    required CurrencyCode fromCurrency,
    required CurrencyCode toCurrency,
  }) {
    return euroCurrencyFormatter.convertMinor(
      amountMinor: amountMinor,
      fromCurrency: fromCurrency,
      toCurrency: toCurrency,
    );
  }

  void _reformatMonetaryDraftController({
    required TextEditingController controller,
    required String fieldName,
    required CurrencyCode previousCurrency,
    required CurrencyCode nextCurrency,
    required String locale,
  }) {
    final raw = controller.text.trim();
    if (raw.isEmpty) {
      return;
    }
    final parsedMinor = _moneyCodec.parseToMinor(
      raw: raw,
      currency: previousCurrency,
      locale: locale,
    );
    if (parsedMinor == null) {
      developer.log(
        'Reformatação monetária ignorada em $fieldName: '
        'valor inválido "$raw" para ${previousCurrency.code}. '
        'O save continuará bloqueado até correção manual.',
        name: 'AdminTariffsScreen',
        level: 900,
      );
      return;
    }
    final convertedMinor = _convertMinor(
      amountMinor: parsedMinor,
      fromCurrency: previousCurrency,
      toCurrency: nextCurrency,
    );
    final formatted = _moneyCodec.formatMinor(
      amountMinor: convertedMinor,
      currency: nextCurrency,
      locale: locale,
    );
    controller.value = controller.value.copyWith(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
      composing: TextRange.empty,
    );
  }

  String? _buildEurEquivalentHint({
    required String raw,
    required CurrencyCode sourceCurrency,
  }) {
    final locale = _moneyLocaleTag();
    if (sourceCurrency == CurrencyCode.eur) {
      return null;
    }
    final parsedMinor = _moneyCodec.parseToMinor(
      raw: raw,
      currency: sourceCurrency,
      locale: locale,
    );
    if (parsedMinor == null) {
      return null;
    }
    final eurMinor = _convertMinor(
      amountMinor: parsedMinor,
      fromCurrency: sourceCurrency,
      toCurrency: CurrencyCode.eur,
    );
    final formattedEur = euroCurrencyFormatter.formatMinor(
      eurMinor,
      locale: locale,
      sourceCurrency: CurrencyCode.eur,
      currency: CurrencyCode.eur,
    );
    return '≈ $formattedEur';
  }

  int? _parseMoneyMinor({
    required TextEditingController controller,
    required CurrencyCode currency,
    required String fieldName,
  }) {
    final locale = _moneyLocaleTag();
    final raw = controller.text;
    final parsed = _moneyCodec.parseToMinor(
      raw: raw,
      currency: currency,
      locale: locale,
    );
    if (parsed == null) {
      developer.log(
        'Valor monetário inválido em $fieldName: "$raw".',
        name: 'AdminTariffsScreen',
      );
    }
    return parsed;
  }

  double? _parseDouble(String value) {
    final sanitized = AppValidators.normalizeDecimalInput(value);
    if (sanitized == null) {
      return null;
    }
    return double.tryParse(sanitized);
  }

  void _showMultiplierError() {
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.adminTariffsMissingFieldsError)),
    );
  }

  void _showTimeRangeError(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  List<_WeekdayOption> _weekdayOptions() {
    return const [
      _WeekdayOption(weekday: DateTime.monday, label: 'Seg'),
      _WeekdayOption(weekday: DateTime.tuesday, label: 'Ter'),
      _WeekdayOption(weekday: DateTime.wednesday, label: 'Qua'),
      _WeekdayOption(weekday: DateTime.thursday, label: 'Qui'),
      _WeekdayOption(weekday: DateTime.friday, label: 'Sex'),
      _WeekdayOption(weekday: DateTime.saturday, label: 'Sáb'),
      _WeekdayOption(weekday: DateTime.sunday, label: 'Dom'),
    ];
  }

  String _moneyLocaleTag() {
    return Localizations.localeOf(context).toString();
  }
}

class _ParsedTimeRangePeriod {
  const _ParsedTimeRangePeriod({
    required this.draft,
    required this.startMinutes,
    required this.endMinutes,
    required this.multiplier,
  });

  final TariffTimeRangePeriodDraft draft;
  final int startMinutes;
  final int endMinutes;
  final double multiplier;
}

class _WeekdayOption {
  final int weekday;
  final String label;

  const _WeekdayOption({required this.weekday, required this.label});
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.description});

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppTypography.title),
        const SizedBox(height: AppSpacing.s4),
        Text(description, style: AppTypography.bodySmall),
      ],
    );
  }
}

class _DistanceTierCard extends StatelessWidget {
  const _DistanceTierCard({
    required this.title,
    required this.startLabel,
    required this.isLocked,
    required this.lockedNote,
    required this.lockedReason,
    required this.blockedSemanticsLabel,
    required this.onLockedTap,
    required this.child,
  });

  final String title;
  final String startLabel;
  final bool isLocked;
  final String? lockedNote;
  final String? lockedReason;
  final String blockedSemanticsLabel;
  final VoidCallback? onLockedTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final content = Container(
      padding: const EdgeInsets.all(AppSpacing.s16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.s16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(title, style: AppTypography.title)),
              if (isLocked)
                const Icon(
                  Icons.lock_outline,
                  size: 18,
                  color: AppColors.textTertiary,
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.s8),
          Text(startLabel, style: AppTypography.bodySmall),
          if (isLocked && lockedNote != null) ...[
            const SizedBox(height: AppSpacing.s8),
            Text(
              lockedNote!,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
          if (isLocked && lockedReason != null) ...[
            const SizedBox(height: AppSpacing.s4),
            Text(
              lockedReason!,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textTertiary,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.s12),
          child,
        ],
      ),
    );

    if (!isLocked) {
      return content;
    }

    return Semantics(
      button: true,
      enabled: false,
      label: blockedSemanticsLabel,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onLockedTap,
          borderRadius: BorderRadius.circular(AppSpacing.s16),
          child: AbsorbPointer(
            child: Opacity(opacity: 0.6, child: content),
          ),
        ),
      ),
    );
  }
}

class _MultiplierCard extends StatelessWidget {
  const _MultiplierCard({
    required this.title,
    required this.enabled,
    required this.onToggle,
    required this.child,
  });

  final String title;
  final bool enabled;
  final ValueChanged<bool> onToggle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.s16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(title, style: AppTypography.title)),
              Switch(
                value: enabled,
                onChanged: onToggle,
                activeThumbColor: AppColors.brand,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s8),
          AbsorbPointer(
            absorbing: !enabled,
            child: Opacity(opacity: enabled ? 1 : 0.5, child: child),
          ),
        ],
      ),
    );
  }
}

class _TimePickerField extends StatelessWidget {
  const _TimePickerField({
    required this.label,
    required this.time,
    required this.onSelect,
  });

  final String label;
  final TimeOfDay? time;
  final VoidCallback? onSelect;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onSelect,
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.s16),
        side: const BorderSide(color: AppColors.border),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.s12),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTypography.bodySmall),
          const SizedBox(height: AppSpacing.s4),
          Text(
            time == null ? '--:--' : time!.format(context),
            style: AppTypography.body,
          ),
        ],
      ),
    );
  }
}

class _TimeRangePeriodLabels {
  const _TimeRangePeriodLabels({
    required this.emptyState,
    required this.addAction,
    required this.removeAction,
    required this.periodLabelBuilder,
    required this.startLabel,
    required this.endLabel,
    required this.multiplierLabel,
  });

  final String emptyState;
  final String addAction;
  final String removeAction;
  final String Function(int) periodLabelBuilder;
  final String startLabel;
  final String endLabel;
  final String multiplierLabel;
}

class _TimeRangePeriodList extends StatelessWidget {
  const _TimeRangePeriodList({
    required this.periods,
    required this.isEnabled,
    required this.onAdd,
    required this.onRemove,
    required this.onSelectStart,
    required this.onSelectEnd,
    required this.labels,
    required this.maxReached,
    required this.maxReachedLabel,
    required this.legacyOverflowLabel,
  });

  final List<TariffTimeRangePeriodDraft> periods;
  final bool isEnabled;
  final VoidCallback? onAdd;
  final ValueChanged<TariffTimeRangePeriodDraft>? onRemove;
  final ValueChanged<TariffTimeRangePeriodDraft>? onSelectStart;
  final ValueChanged<TariffTimeRangePeriodDraft>? onSelectEnd;
  final _TimeRangePeriodLabels labels;
  final bool maxReached;
  final String maxReachedLabel;
  final String? legacyOverflowLabel;

  @override
  Widget build(BuildContext context) {
    final errorColor = Theme.of(context).colorScheme.error;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (periods.isEmpty)
          Text(labels.emptyState, style: AppTypography.bodySmall)
        else
          ...List<Widget>.generate(periods.length, (index) {
            final period = periods[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.s12),
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.s12),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(AppSpacing.s12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            labels.periodLabelBuilder(index + 1),
                            style: AppTypography.bodySmall,
                          ),
                        ),
                        TextButton.icon(
                          onPressed: isEnabled
                              ? () => onRemove?.call(period)
                              : null,
                          icon: const Icon(Icons.delete_outline),
                          label: Text(labels.removeAction),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: _TimePickerField(
                            label: labels.startLabel,
                            time: _minutesToTime(period.startMinutes),
                            onSelect: isEnabled
                                ? () => onSelectStart?.call(period)
                                : null,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.s12),
                        Expanded(
                          child: _TimePickerField(
                            label: labels.endLabel,
                            time: _minutesToTime(period.endMinutes),
                            onSelect: isEnabled
                                ? () => onSelectEnd?.call(period)
                                : null,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.s12),
                    TextField(
                      controller: period.multiplierController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: [
                        AppInputFormatters.decimalLocalized(
                          maxDecimalDigits: 2,
                        ),
                      ],
                      decoration: InputDecoration(
                        labelText: labels.multiplierLabel,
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
                      ),
                      enabled: isEnabled,
                    ),
                  ],
                ),
              ),
            );
          }),
        if (legacyOverflowLabel != null)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.s8),
            child: Text(
              legacyOverflowLabel!,
              style: AppTypography.bodySmall.copyWith(color: errorColor),
            ),
          ),
        if (maxReached)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.s8),
            child: Text(
              maxReachedLabel,
              style: AppTypography.bodySmall.copyWith(color: errorColor),
            ),
          ),
        OutlinedButton.icon(
          onPressed: isEnabled ? onAdd : null,
          icon: const Icon(Icons.add),
          label: Text(labels.addAction),
        ),
      ],
    );
  }

  TimeOfDay? _minutesToTime(int? minutes) {
    if (minutes == null) {
      return null;
    }
    final hour = minutes ~/ 60;
    final minute = minutes % 60;
    return TimeOfDay(hour: hour, minute: minute);
  }
}

class _HolidayList extends StatelessWidget {
  const _HolidayList({
    required this.dates,
    required this.enabled,
    required this.onAdd,
    required this.onRemove,
  });

  final List<DateTime> dates;
  final bool enabled;
  final VoidCallback? onAdd;
  final ValueChanged<DateTime>? onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final formatter = DateFormat('dd/MM/yyyy');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AppSpacing.s8,
          runSpacing: AppSpacing.s8,
          children: dates.isEmpty
              ? [
                  Text(
                    l10n.adminTariffsHolidayEmpty,
                    style: AppTypography.bodySmall,
                  ),
                ]
              : dates
                    .map(
                      (date) => Chip(
                        label: Text(formatter.format(date)),
                        onDeleted: enabled ? () => onRemove?.call(date) : null,
                      ),
                    )
                    .toList(),
        ),
        const SizedBox(height: AppSpacing.s12),
        OutlinedButton.icon(
          onPressed: enabled ? onAdd : null,
          icon: const Icon(Icons.add),
          label: Text(l10n.adminTariffsHolidayAddDate),
        ),
      ],
    );
  }
}
