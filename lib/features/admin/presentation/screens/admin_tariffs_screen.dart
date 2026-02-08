import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../app/ui/components/app_button.dart';
import '../../../../app/presentation/widgets/settings_action_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../core/domain/value_objects/money.dart';
import '../../../pricing/domain/entities/tariff.dart';
import '../../../pricing/domain/entities/tariff_multiplier_rule.dart';
import '../../../pricing/domain/entities/tariff_penalty_fees.dart';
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
  late final TextEditingController _baseController;
  late final TextEditingController _perKmController;
  late final TextEditingController _perMinController;
  late final TextEditingController _perWaitMinController;
  late final TextEditingController _lateCancellationController;
  late final TextEditingController _noShowController;
  late final TextEditingController _dayMultiplierController;
  late final TextEditingController _timeMultiplierController;
  late final TextEditingController _holidayMultiplierController;

  bool _initialized = false;
  bool _dayMultiplierEnabled = false;
  bool _timeMultiplierEnabled = false;
  bool _holidayMultiplierEnabled = false;
  final Set<int> _selectedWeekdays = <int>{};
  TimeOfDay? _timeRangeStart;
  TimeOfDay? _timeRangeEnd;
  List<DateTime> _holidayDates = <DateTime>[];

  @override
  void initState() {
    super.initState();
    _baseController = TextEditingController();
    _perKmController = TextEditingController();
    _perMinController = TextEditingController();
    _perWaitMinController = TextEditingController();
    _lateCancellationController = TextEditingController();
    _noShowController = TextEditingController();
    _dayMultiplierController = TextEditingController();
    _timeMultiplierController = TextEditingController();
    _holidayMultiplierController = TextEditingController();
  }

  @override
  void dispose() {
    _baseController.dispose();
    _perKmController.dispose();
    _perMinController.dispose();
    _perWaitMinController.dispose();
    _lateCancellationController.dispose();
    _noShowController.dispose();
    _dayMultiplierController.dispose();
    _timeMultiplierController.dispose();
    _holidayMultiplierController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(adminTariffControllerProvider);

    ref.listen<AdminTariffState>(adminTariffControllerProvider,
        (previous, next) {
      if (previous?.status == next.status) {
        return;
      }
      if (next.status == AdminTariffStatus.success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.adminTariffsSaveSuccess)),
        );
        ref.read(adminTariffControllerProvider.notifier).resetStatus();
      }
      if (next.status == AdminTariffStatus.error &&
          next.errorMessage == 'save_failed') {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.adminTariffsSaveError)),
        );
        ref.read(adminTariffControllerProvider.notifier).resetStatus();
      }
    });

    if (!_initialized && state.tariff != null) {
      _populateForm(state.tariff!);
      _initialized = true;
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l10n.adminTariffsTitle),
        actions: [
          SettingsActionButton(tooltip: l10n.settingsAction),
        ],
      ),
      body: SafeArea(
        child: state.isLoading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.s24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.adminTariffsTitle,
                      style: AppTypography.headline,
                    ),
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
                    const SizedBox(height: AppSpacing.s24),
                    _SectionHeader(
                      title: l10n.adminTariffsBaseSectionTitle,
                      description: l10n.adminTariffsBaseSectionDescription,
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    _numberField(
                      controller: _baseController,
                      label: l10n.adminTariffsBaseFeeLabel,
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    _numberField(
                      controller: _perKmController,
                      label: l10n.adminTariffsPerKmFeeLabel,
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    _numberField(
                      controller: _perMinController,
                      label: l10n.adminTariffsPerMinFeeLabel,
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    _numberField(
                      controller: _perWaitMinController,
                      label: l10n.adminTariffsPerWaitMinFeeLabel,
                    ),
                    const SizedBox(height: AppSpacing.s24),
                    _SectionHeader(
                      title: l10n.adminTariffsPenaltySectionTitle,
                      description: l10n.adminTariffsPenaltySectionDescription,
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    _numberField(
                      controller: _lateCancellationController,
                      label: l10n.adminTariffsPenaltyLateCancellationLabel,
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    _numberField(
                      controller: _noShowController,
                      label: l10n.adminTariffsPenaltyNoShowLabel,
                    ),
                    const SizedBox(height: AppSpacing.s24),
                    _SectionHeader(
                      title: l10n.adminTariffsMultiplierSectionTitle,
                      description: l10n.adminTariffsMultiplierSectionDescription,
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
                                .map((option) => FilterChip(
                                      label: Text(option.label),
                                      selected: _selectedWeekdays
                                          .contains(option.weekday),
                                      onSelected: _dayMultiplierEnabled
                                          ? (selected) {
                                              setState(() {
                                                if (selected) {
                                                  _selectedWeekdays
                                                      .add(option.weekday);
                                                } else {
                                                  _selectedWeekdays
                                                      .remove(option.weekday);
                                                }
                                              });
                                            }
                                          : null,
                                    ))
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
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: _TimePickerField(
                                  label:
                                      l10n.adminTariffsTimeRangeStartLabel,
                                  time: _timeRangeStart,
                                  onSelect: _timeMultiplierEnabled
                                      ? _selectTimeRangeStart
                                      : null,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.s16),
                              Expanded(
                                child: _TimePickerField(
                                  label: l10n.adminTariffsTimeRangeEndLabel,
                                  time: _timeRangeEnd,
                                  onSelect: _timeMultiplierEnabled
                                      ? _selectTimeRangeEnd
                                      : null,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.s16),
                          _decimalField(
                            controller: _timeMultiplierController,
                            label: l10n.adminTariffsTimeRangeMultiplierLabel,
                            enabled: _timeMultiplierEnabled,
                          ),
                        ],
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

  Widget _numberField({
    required TextEditingController controller,
    required String label,
  }) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      decoration: _inputDecoration(label),
    );
  }

  Widget _decimalField({
    required TextEditingController controller,
    required String label,
    required bool enabled,
  }) {
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: _inputDecoration(label),
      enabled: enabled,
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

  void _populateForm(Tariff tariff) {
    _baseController.text = tariff.baseCents.toString();
    _perKmController.text = tariff.perKmCents.toString();
    _perMinController.text = tariff.perMinCents.toString();
    _perWaitMinController.text = tariff.perWaitMinCents.toString();
    _lateCancellationController.text =
        tariff.penaltyFees.lateCancellationCents.toString();
    _noShowController.text = tariff.penaltyFees.noShowCents.toString();
    final dayRule = _findRule(tariff, TariffMultiplierType.dayOfWeek);
    if (dayRule != null) {
      _dayMultiplierEnabled = true;
      _selectedWeekdays
        ..clear()
        ..addAll(dayRule.daysOfWeek);
      _dayMultiplierController.text = dayRule.multiplier.toString();
    }
    final timeRule = _findRule(tariff, TariffMultiplierType.timeRange);
    if (timeRule != null && timeRule.timeRange != null) {
      _timeMultiplierEnabled = true;
      _timeRangeStart = _minutesToTime(timeRule.timeRange!.startMinutes);
      _timeRangeEnd = _minutesToTime(timeRule.timeRange!.endMinutes);
      _timeMultiplierController.text = timeRule.multiplier.toString();
    }
    final holidayRule = _findRule(tariff, TariffMultiplierType.holiday);
    if (holidayRule != null) {
      _holidayMultiplierEnabled = true;
      _holidayDates = List<DateTime>.from(holidayRule.holidayDates);
      _holidayMultiplierController.text = holidayRule.multiplier.toString();
    }
  }

  TariffMultiplierRule? _findRule(Tariff tariff, TariffMultiplierType type) {
    for (final rule in tariff.multiplierRules) {
      if (rule.type == type) {
        return rule;
      }
    }
    return null;
  }

  TimeOfDay _minutesToTime(int minutes) {
    final hour = minutes ~/ 60;
    final minute = minutes % 60;
    return TimeOfDay(hour: hour, minute: minute);
  }

  Future<void> _selectTimeRangeStart() async {
    final selected = await showTimePicker(
      context: context,
      initialTime: _timeRangeStart ?? const TimeOfDay(hour: 8, minute: 0),
    );
    if (selected == null) {
      return;
    }
    setState(() {
      _timeRangeStart = selected;
    });
  }

  Future<void> _selectTimeRangeEnd() async {
    final selected = await showTimePicker(
      context: context,
      initialTime: _timeRangeEnd ?? const TimeOfDay(hour: 18, minute: 0),
    );
    if (selected == null) {
      return;
    }
    setState(() {
      _timeRangeEnd = selected;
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
      }.toList()
        ..sort();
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
    final base = int.tryParse(_baseController.text);
    final perKm = int.tryParse(_perKmController.text);
    final perMin = int.tryParse(_perMinController.text);
    final perWait = int.tryParse(_perWaitMinController.text);
    final lateCancellation = int.tryParse(_lateCancellationController.text);
    final noShow = int.tryParse(_noShowController.text);

    if (base == null ||
        perKm == null ||
        perMin == null ||
        perWait == null ||
        lateCancellation == null ||
        noShow == null) {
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
      final multiplier = _parseDouble(_timeMultiplierController.text);
      final start = _timeRangeStart;
      final end = _timeRangeEnd;
      if (multiplier == null || start == null || end == null) {
        _showMultiplierError();
        return;
      }
      rules.add(
        TariffMultiplierRule(
          id: 'time_range',
          type: TariffMultiplierType.timeRange,
          multiplier: multiplier,
          timeRange: TariffTimeRange(
            startMinutes: start.hour * 60 + start.minute,
            endMinutes: end.hour * 60 + end.minute,
          ),
        ),
      );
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
      id: currentTariff?.id ?? 'default',
      base: Money(amountMinor: base, currency: CurrencyCode.eur),
      perKm: Money(amountMinor: perKm, currency: CurrencyCode.eur),
      perMinute: Money(amountMinor: perMin, currency: CurrencyCode.eur),
      perWaitMinute: Money(amountMinor: perWait, currency: CurrencyCode.eur),
      penaltyFees: TariffPenaltyFees(
        lateCancellation: Money(amountMinor: lateCancellation, currency: CurrencyCode.eur),
        noShow: Money(amountMinor: noShow, currency: CurrencyCode.eur),
      ),
      multiplierRules: rules,
      createdAt: currentTariff?.createdAt,
      updatedAt: currentTariff?.updatedAt,
    );
    developer.log('A submeter tarifário atualizado.',
        name: 'AdminTariffsScreen');
    ref.read(adminTariffControllerProvider.notifier).saveTariff(tariff);
  }

  double? _parseDouble(String value) {
    final sanitized = value.replaceAll(',', '.');
    return double.tryParse(sanitized);
  }

  void _showMultiplierError() {
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.adminTariffsMissingFieldsError)),
    );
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
              Expanded(
                child: Text(
                  title,
                  style: AppTypography.title,
                ),
              ),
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
            child: Opacity(
              opacity: enabled ? 1 : 0.5,
              child: child,
            ),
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
            time == null
                ? '--:--'
                : time!.format(context),
            style: AppTypography.body,
          ),
        ],
      ),
    );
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
                      onDeleted: enabled
                          ? () => onRemove?.call(date)
                          : null,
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
