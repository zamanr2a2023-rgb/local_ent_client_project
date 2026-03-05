import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../app/ui/components/app_button.dart';
import '../../../../app/presentation/widgets/settings_action_button.dart';
import '../../../../core/domain/value_objects/reminder_offset_policy.dart';
import '../../../../core/presentation/validators/app_input_formatters.dart';
import '../../../../core/presentation/validators/app_validators.dart';
import '../../../../core/presentation/validators/form_focus_helper.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../events/domain/entities/scheduled_event_target_type.dart';
import '../providers/admin_event_action_controller.dart';
import '../widgets/admin_event_driver_target_picker_sheet.dart';

class AdminEventsScreen extends ConsumerStatefulWidget {
  const AdminEventsScreen({super.key});

  @override
  ConsumerState<AdminEventsScreen> createState() => _AdminEventsScreenState();
}

class _AdminEventsScreenState extends ConsumerState<AdminEventsScreen> {
  static const int _defaultReminderOffsetMinutes =
      ReminderOffsetPolicy.defaultEventOffsetMinutes;
  static const int _minReminderOffsetMinutes = ReminderOffsetPolicy.minMinutes;
  static const int _maxReminderOffsetMinutes =
      ReminderOffsetPolicy.maxWriteMinutes;
  static const int _maxReminderOffsetsPerEvent =
      ReminderOffsetPolicy.maxOffsetsPerEntity;
  static const int _maxTargetDrivers = 200;

  final _formKey = GlobalKey<FormState>();
  final _titleFieldKey = GlobalKey<FormFieldState<String>>();
  final _messageFieldKey = GlobalKey<FormFieldState<String>>();
  final _titleController = TextEditingController();
  final _messageController = TextEditingController();
  final _reminderOffsetController = TextEditingController();
  final _titleFocusNode = FocusNode();
  final _messageFocusNode = FocusNode();
  ScheduledEventTargetType _targetType = ScheduledEventTargetType.broadcast;
  Set<String> _selectedDriverIds = <String>{};
  DateTime _scheduledAt = DateTime.now().add(const Duration(hours: 1));
  List<int> _reminderOffsetsMinutes = const [_defaultReminderOffsetMinutes];
  bool _showTargetError = false;

  @override
  void dispose() {
    _titleController.dispose();
    _messageController.dispose();
    _reminderOffsetController.dispose();
    _titleFocusNode.dispose();
    _messageFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    ref.listen(adminEventActionControllerProvider, (previous, next) {
      if (next.isSuccess) {
        _showSnackBar(context, l10n.adminEventsSuccess, isError: false);
        ref.read(adminEventActionControllerProvider.notifier).reset();
        _titleController.clear();
        _messageController.clear();
        _reminderOffsetController.clear();
        setState(() {
          _reminderOffsetsMinutes = const [_defaultReminderOffsetMinutes];
          _selectedDriverIds = <String>{};
          _showTargetError = false;
        });
      }
      if (next.errorMessage != null) {
        _showSnackBar(context, next.errorMessage!, isError: true);
      }
    });
    final actionState = ref.watch(adminEventActionControllerProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l10n.adminEventsTitle),
        actions: [
          SettingsActionButton(tooltip: l10n.settingsAction),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.s24),
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.adminEventsHeadline,
                  style: AppTypography.headline,
                ),
                const SizedBox(height: AppSpacing.s8),
                Text(
                  l10n.adminEventsDescription,
                  style: AppTypography.body,
                ),
                const SizedBox(height: AppSpacing.s24),
                _TargetTypeSelector(
                  selected: _targetType,
                  onChanged: (value) {
                    setState(() {
                      _targetType = value;
                      if (_targetType == ScheduledEventTargetType.broadcast) {
                        _selectedDriverIds = <String>{};
                      }
                    });
                  },
                ),
                const SizedBox(height: AppSpacing.s16),
                if (_targetType == ScheduledEventTargetType.driver)
                  AdminEventDriverTargetPicker(
                    selectedDriverIds: _selectedDriverIds,
                    maxSelectionCount: _maxTargetDrivers,
                    onChanged: (driverIds) {
                      setState(() {
                        _selectedDriverIds = driverIds;
                        if (_selectedDriverIds.isNotEmpty) {
                          _showTargetError = false;
                        }
                      });
                    },
                  ),
                if (_showTargetError) ...[
                  const SizedBox(height: AppSpacing.s8),
                  Text(
                    'Selecione pelo menos um motorista.',
                    style: AppTypography.bodySmall.copyWith(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.s16),
                TextFormField(
                  key: _titleFieldKey,
                  focusNode: _titleFocusNode,
                  controller: _titleController,
                  decoration: InputDecoration(
                    labelText: l10n.adminEventsTitleLabel,
                    filled: true,
                    fillColor: AppColors.surface,
                  ),
                  validator: AppValidators.compose([
                    AppValidators.requiredTrimmed(
                      message: 'Preencha o título do alerta.',
                    ),
                    AppValidators.maxLength(
                      max: 120,
                      message: 'Introduza no máximo 120 caracteres.',
                    ),
                  ]),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: AppSpacing.s16),
                TextFormField(
                  key: _messageFieldKey,
                  focusNode: _messageFocusNode,
                  controller: _messageController,
                  maxLines: 4,
                  decoration: InputDecoration(
                    labelText: l10n.adminEventsMessageLabel,
                    filled: true,
                    fillColor: AppColors.surface,
                  ),
                  validator: AppValidators.compose([
                    AppValidators.requiredTrimmed(
                      message: 'Preencha a mensagem do alerta.',
                    ),
                    AppValidators.maxLength(
                      max: 500,
                      message: 'Introduza no máximo 500 caracteres.',
                    ),
                  ]),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: AppSpacing.s16),
                _SchedulePicker(
                  scheduledAt: _scheduledAt,
                  onChanged: (value) => setState(() => _scheduledAt = value),
                ),
                const SizedBox(height: AppSpacing.s16),
                _ReminderOffsetsEditor(
                  reminderOffsetController: _reminderOffsetController,
                  reminderOffsetsMinutes: _reminderOffsetsMinutes,
                  onAddOffset: () => _handleAddReminderOffset(context),
                  onRemoveOffset: (offset) =>
                      _handleRemoveReminderOffset(offset),
                ),
                const SizedBox(height: AppSpacing.s24),
                AppPrimaryButton(
                  label: l10n.adminEventsSubmitLabel,
                  onPressed: actionState.isLoading || !_canSubmit()
                      ? null
                      : () => _handleSubmit(context),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _handleSubmit(BuildContext context) async {
    final isValid = await FormFocusHelper.focusFirstInvalidOnSubmit(
      context: context,
      formKey: _formKey,
      orderedTargets: <FormFieldFocusTarget>[
        FormFieldFocusTarget(
          fieldKey: _titleFieldKey,
          focusNode: _titleFocusNode,
        ),
        FormFieldFocusTarget(
          fieldKey: _messageFieldKey,
          focusNode: _messageFocusNode,
        ),
      ],
    );
    if (!isValid) {
      return;
    }
    final targetInvalid =
        _targetType == ScheduledEventTargetType.driver &&
        _selectedDriverIds.isEmpty;
    if (targetInvalid) {
      setState(() {
        _showTargetError = true;
      });
      return;
    }

    developer.log(
      'A enviar alerta targetType=${_targetType.name} selectedCount=${_selectedDriverIds.length} scheduledAt=$_scheduledAt reminderOffsets=$_reminderOffsetsMinutes reminderOffsetsCount=${_reminderOffsetsMinutes.length}.',
      name: 'AdminEventsScreen',
    );
    await ref
        .read(adminEventActionControllerProvider.notifier)
        .createEvent(
          targetType: _targetType,
          targetIds: _targetType == ScheduledEventTargetType.broadcast
              ? const <String>[]
              : _selectedDriverIds.toList(growable: false),
          title: _titleController.text.trim(),
          message: _messageController.text.trim(),
          scheduledAt: _scheduledAt,
          reminderOffsetsMinutes: _reminderOffsetsMinutes,
        );
    if (!context.mounted) {
      return;
    }
    if (ref.read(adminEventActionControllerProvider).errorMessage == null) {
      FocusScope.of(context).unfocus();
    }
  }

  bool _canSubmit() {
    final title = _titleController.text.trim();
    final message = _messageController.text.trim();
    final hasTarget =
        _targetType == ScheduledEventTargetType.broadcast ||
        _selectedDriverIds.isNotEmpty;
    final remindersValid = _reminderOffsetsMinutes.isNotEmpty;
    return title.isNotEmpty &&
        title.length <= 120 &&
        message.isNotEmpty &&
        message.length <= 500 &&
        hasTarget &&
        remindersValid;
  }

  void _handleAddReminderOffset(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (_reminderOffsetsMinutes.length >= _maxReminderOffsetsPerEvent) {
      _showSnackBar(
        context,
        l10n.adminEventsReminderMaxOffsets(_maxReminderOffsetsPerEvent),
        isError: true,
      );
      return;
    }

    final rawValue = _reminderOffsetController.text.trim();
    final offset = int.tryParse(rawValue);
    if (offset == null ||
        offset < _minReminderOffsetMinutes ||
        offset > _maxReminderOffsetMinutes) {
      _showSnackBar(
        context,
        l10n.adminEventsReminderInvalidRange(
          _minReminderOffsetMinutes,
          _maxReminderOffsetMinutes,
        ),
        isError: true,
      );
      return;
    }

    if (_reminderOffsetsMinutes.contains(offset)) {
      _showSnackBar(
        context,
        l10n.adminEventsReminderDuplicateOffset,
        isError: true,
      );
      return;
    }

    setState(() {
      _reminderOffsetsMinutes = [..._reminderOffsetsMinutes, offset]
        ..sort((a, b) => a.compareTo(b));
      _reminderOffsetController.clear();
    });
  }

  void _handleRemoveReminderOffset(int offset) {
    setState(() {
      final next = _reminderOffsetsMinutes.where((item) => item != offset);
      if (next.isEmpty) {
        _reminderOffsetsMinutes = const [_defaultReminderOffsetMinutes];
        return;
      }
      _reminderOffsetsMinutes = next.toList(growable: false)
        ..sort((a, b) => a.compareTo(b));
    });
  }

  void _showSnackBar(
    BuildContext context,
    String message, {
    required bool isError,
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppColors.error : AppColors.success,
      ),
    );
  }
}

class _ReminderOffsetsEditor extends StatelessWidget {
  const _ReminderOffsetsEditor({
    required this.reminderOffsetController,
    required this.reminderOffsetsMinutes,
    required this.onAddOffset,
    required this.onRemoveOffset,
  });

  final TextEditingController reminderOffsetController;
  final List<int> reminderOffsetsMinutes;
  final VoidCallback onAddOffset;
  final ValueChanged<int> onRemoveOffset;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.adminEventsRemindersLabel,
          style: AppTypography.title,
        ),
        const SizedBox(height: AppSpacing.s8),
        Text(
          l10n.adminEventsRemindersHint,
          style: AppTypography.bodySmall,
        ),
        const SizedBox(height: AppSpacing.s8),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: reminderOffsetController,
                keyboardType: TextInputType.number,
                inputFormatters: [AppInputFormatters.integerOnly],
                decoration: InputDecoration(
                  labelText: l10n.adminEventsReminderInputLabel,
                  filled: true,
                  fillColor: AppColors.surface,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.s8),
            OutlinedButton(
              onPressed: onAddOffset,
              child: Text(l10n.adminEventsReminderAddAction),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.s8),
        Wrap(
          spacing: AppSpacing.s8,
          runSpacing: AppSpacing.s8,
          children: reminderOffsetsMinutes
              .map(
                (offset) => InputChip(
                  label: Text(l10n.adminEventsReminderOffsetChip(offset)),
                  onDeleted: () => onRemoveOffset(offset),
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}

class _TargetTypeSelector extends StatelessWidget {
  const _TargetTypeSelector({
    required this.selected,
    required this.onChanged,
  });

  final ScheduledEventTargetType selected;
  final ValueChanged<ScheduledEventTargetType> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.adminEventsTargetLabel,
          style: AppTypography.title,
        ),
        const SizedBox(height: AppSpacing.s8),
        Wrap(
          spacing: AppSpacing.s8,
          children: [
            ChoiceChip(
              label: Text(l10n.adminEventsTargetBroadcast),
              selected: selected == ScheduledEventTargetType.broadcast,
              onSelected: (_) => onChanged(ScheduledEventTargetType.broadcast),
            ),
            ChoiceChip(
              label: Text(l10n.adminEventsTargetDriver),
              selected: selected == ScheduledEventTargetType.driver,
              onSelected: (_) => onChanged(ScheduledEventTargetType.driver),
            ),
          ],
        ),
      ],
    );
  }
}

class _SchedulePicker extends StatelessWidget {
  const _SchedulePicker({
    required this.scheduledAt,
    required this.onChanged,
  });

  final DateTime scheduledAt;
  final ValueChanged<DateTime> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final dateFormat = DateFormat.yMMMMd(locale);
    final timeFormat = DateFormat.Hm(locale);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.adminEventsScheduleLabel,
          style: AppTypography.title,
        ),
        const SizedBox(height: AppSpacing.s8),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _pickDate(context),
                icon: const Icon(Icons.date_range),
                label: Text(dateFormat.format(scheduledAt)),
              ),
            ),
            const SizedBox(width: AppSpacing.s8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _pickTime(context),
                icon: const Icon(Icons.access_time),
                label: Text(timeFormat.format(scheduledAt)),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _pickDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: scheduledAt,
      firstDate: DateTime.now(),
      lastDate: DateTime(DateTime.now().year + 1),
      locale: Localizations.localeOf(context),
    );
    if (picked != null) {
      onChanged(
        DateTime(
          picked.year,
          picked.month,
          picked.day,
          scheduledAt.hour,
          scheduledAt.minute,
        ),
      );
    }
  }

  Future<void> _pickTime(BuildContext context) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(scheduledAt),
    );
    if (picked != null) {
      onChanged(
        DateTime(
          scheduledAt.year,
          scheduledAt.month,
          scheduledAt.day,
          picked.hour,
          picked.minute,
        ),
      );
    }
  }
}
