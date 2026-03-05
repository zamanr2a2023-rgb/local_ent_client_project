import 'dart:developer' as developer;
import '../../../../app/presentation/navigation/app_routes.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../app/ui/components/app_button.dart';
import '../../../../core/domain/value_objects/reminder_offset_policy.dart';
import '../../../../core/presentation/validators/app_validators.dart';
import '../../../../core/presentation/validators/form_focus_helper.dart';
import '../../../trips/domain/entities/reservation.dart';
import '../../../trips/domain/entities/reservation_draft.dart';
import '../../../trips/domain/entities/reservation_recurring_series_draft.dart';
import '../providers/reservation_action_provider.dart';
import '../providers/reservation_draft_provider.dart';
import '../providers/reservation_overview_provider.dart';

const _maxRecurringDurationDays = 90;
const _reminderOptionsMinutes = <int>[10, 15, 30, 45, 60];
const _weekdayLabels = <int, String>{
  DateTime.monday: 'Seg',
  DateTime.tuesday: 'Ter',
  DateTime.wednesday: 'Qua',
  DateTime.thursday: 'Qui',
  DateTime.friday: 'Sex',
  DateTime.saturday: 'Sáb',
  DateTime.sunday: 'Dom',
};

class ClientReservationFormScreen extends ConsumerStatefulWidget {
  const ClientReservationFormScreen({super.key});

  @override
  ConsumerState<ClientReservationFormScreen> createState() {
    return _ClientReservationFormScreenState();
  }
}

class _ClientReservationFormScreenState
    extends ConsumerState<ClientReservationFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _seriesNameFieldKey = GlobalKey<FormFieldState<String>>();
  final _seriesNameFocusNode = FocusNode();
  Reservation? _editingReservation;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) {
      return;
    }
    _initialized = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is Reservation) {
        _editingReservation = args;
        ref.read(reservationDraftProvider.notifier).loadFromReservation(args);
        developer.log(
          'Rascunho de reserva carregado para edição.',
          name: 'ClientReservationFormScreen',
        );
      } else {
        ref.read(reservationDraftProvider.notifier).clear();
        developer.log(
          'Rascunho de reserva iniciado para nova reserva.',
          name: 'ClientReservationFormScreen',
        );
      }
    });
  }

  @override
  void dispose() {
    _seriesNameFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final draft = ref.watch(reservationDraftProvider);
    final actionState = ref.watch(reservationActionProvider);
    final locale = Localizations.localeOf(context).toString();
    final dateFormat = DateFormat.yMMMMd(locale);
    final timeFormat = DateFormat.Hm(locale);
    final scheduledAt = draft?.scheduledAt ?? DateTime.now();
    final recurringSeries = draft?.recurringSeries;
    final legacyReminderOffsets = recurringSeries == null
        ? const <int>[]
        : _legacyReminderOffsets(recurringSeries);
    final isEditing = _editingReservation != null;
    final isEditingRecurring =
        isEditing && _editingReservation?.recurrence != null;
    final canSubmit = _canSubmit(draft);
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Editar reserva' : 'Nova reserva'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            children: <Widget>[
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(AppSpacing.s24),
                  children: <Widget>[
                    _SectionTitle(label: 'Detalhes'),
                    const SizedBox(height: AppSpacing.s8),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.calendar_today_outlined),
                      title: const Text('Data e hora'),
                      subtitle: Text(
                        '${dateFormat.format(scheduledAt)} · '
                        '${timeFormat.format(scheduledAt)}',
                      ),
                      onTap: actionState.isSubmitting
                          ? null
                          : () => _pickDateTime(context, scheduledAt),
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.my_location_outlined),
                      title: const Text('Recolha'),
                      subtitle: Text(
                        draft?.pickup?.address ?? 'Selecionar recolha',
                      ),
                      onTap: actionState.isSubmitting
                          ? null
                          : () {
                              Navigator.of(
                                context,
                              ).pushNamed(AppRoutes.clientReservationsPickup);
                            },
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.place_outlined),
                      title: const Text('Destino'),
                      subtitle: Text(
                        draft?.destination?.address ?? 'Selecionar destino',
                      ),
                      onTap: actionState.isSubmitting
                          ? null
                          : () {
                              Navigator.of(context).pushNamed(
                                AppRoutes.clientReservationsDestination,
                              );
                            },
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.directions_car_outlined),
                      title: const Text('Tipo de transporte'),
                      subtitle: Text(
                        draft?.transportType?.name ?? 'Selecionar tipo',
                      ),
                      onTap: actionState.isSubmitting
                          ? null
                          : () {
                              Navigator.of(
                                context,
                              ).pushNamed(
                                AppRoutes.clientReservationsTransport,
                              );
                            },
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    _SectionTitle(label: 'Recorrência'),
                    const SizedBox(height: AppSpacing.s8),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Repetir semanalmente'),
                      subtitle: Text(
                        isEditingRecurring
                            ? 'Série ativa. Para remover, usa a ação de cancelar série.'
                            : 'Cria uma série de reservas para os próximos dias.',
                      ),
                      value: recurringSeries != null,
                      onChanged: actionState.isSubmitting || isEditingRecurring
                          ? null
                          : (enabled) {
                              ref
                                  .read(reservationDraftProvider.notifier)
                                  .setRecurringEnabled(enabled);
                            },
                    ),
                    if (recurringSeries != null) ...<Widget>[
                      const SizedBox(height: AppSpacing.s8),
                      TextFormField(
                        key: _seriesNameFieldKey,
                        focusNode: _seriesNameFocusNode,
                        initialValue: recurringSeries.name,
                        enabled: !actionState.isSubmitting,
                        decoration: const InputDecoration(
                          labelText: 'Nome da série',
                          hintText: 'Ex.: Fisioterapia',
                        ),
                        textInputAction: TextInputAction.next,
                        validator: AppValidators.compose([
                          AppValidators.requiredTrimmed(
                            message: 'Introduza o nome da série.',
                          ),
                          AppValidators.minLength(
                            min: 2,
                            message: 'Introduza pelo menos 2 caracteres.',
                          ),
                          AppValidators.maxLength(
                            max: 80,
                            message: 'Introduza no máximo 80 caracteres.',
                          ),
                        ]),
                        onChanged: (value) {
                          ref
                              .read(reservationDraftProvider.notifier)
                              .updateRecurringName(value);
                          setState(() {});
                        },
                      ),
                      const SizedBox(height: AppSpacing.s12),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.event_repeat_outlined),
                        title: const Text('Dias da semana'),
                        subtitle: Wrap(
                          spacing: AppSpacing.s8,
                          runSpacing: AppSpacing.s8,
                          children: _weekdayLabels.entries.map((entry) {
                            final selected = recurringSeries.daysOfWeek
                                .contains(
                                  entry.key,
                                );
                            return FilterChip(
                              label: Text(entry.value),
                              selected: selected,
                              onSelected: actionState.isSubmitting
                                  ? null
                                  : (_) {
                                      ref
                                          .read(
                                            reservationDraftProvider.notifier,
                                          )
                                          .toggleRecurringDayOfWeek(entry.key);
                                    },
                            );
                          }).toList(),
                        ),
                      ),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.event_outlined),
                        title: const Text('Data de fim da série'),
                        subtitle: Text(
                          dateFormat.format(recurringSeries.endDate),
                        ),
                        onTap: actionState.isSubmitting
                            ? null
                            : () => _pickRecurringEndDate(
                                context,
                                draft: draft,
                                initialDate: recurringSeries.endDate,
                              ),
                      ),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.notifications_outlined),
                        title: const Text('Lembretes antes da reserva'),
                        subtitle: Wrap(
                          spacing: AppSpacing.s8,
                          runSpacing: AppSpacing.s8,
                          children: _reminderOptionsMinutes.map((offset) {
                            final selected = recurringSeries
                                .reminderOffsetsMinutes
                                .contains(offset);
                            return FilterChip(
                              label: Text('$offset min'),
                              selected: selected,
                              onSelected: actionState.isSubmitting
                                  ? null
                                  : (_) {
                                      ref
                                          .read(
                                            reservationDraftProvider.notifier,
                                          )
                                          .toggleRecurringReminderOffset(
                                            offset,
                                          );
                                    },
                            );
                          }).toList(),
                        ),
                      ),
                      if (legacyReminderOffsets.isNotEmpty) ...<Widget>[
                        const SizedBox(height: AppSpacing.s8),
                        Text(
                          'Existem lembretes fora da política (máximo 60 min). Remove-os para guardar.',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: Theme.of(context).colorScheme.error,
                              ),
                        ),
                        const SizedBox(height: AppSpacing.s8),
                        Wrap(
                          spacing: AppSpacing.s8,
                          runSpacing: AppSpacing.s8,
                          children: legacyReminderOffsets
                              .map(
                                (offset) => InputChip(
                                  label: Text('$offset min (fora da política)'),
                                  onDeleted: actionState.isSubmitting
                                      ? null
                                      : () {
                                          ref
                                              .read(
                                                reservationDraftProvider
                                                    .notifier,
                                              )
                                              .removeRecurringReminderOffset(
                                                offset,
                                              );
                                        },
                                ),
                              )
                              .toList(),
                        ),
                      ],
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Notificar no início'),
                        subtitle: const Text(
                          'Envia também um lembrete no momento da reserva.',
                        ),
                        value: recurringSeries.notifyAtStart,
                        onChanged: actionState.isSubmitting
                            ? null
                            : (enabled) {
                                ref
                                    .read(reservationDraftProvider.notifier)
                                    .updateRecurringNotifyAtStart(enabled);
                              },
                      ),
                      const SizedBox(height: AppSpacing.s8),
                      Text(
                        'Timezone: ${recurringSeries.timeZone}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.s24,
                  AppSpacing.s8,
                  AppSpacing.s24,
                  AppSpacing.s24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    if (actionState.failure ==
                        ReservationActionFailure.missingData)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.s12),
                        child: Text(
                          'Preenche todos os campos para continuar.',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: Theme.of(context).colorScheme.error,
                              ),
                        ),
                      ),
                    AppPrimaryButton(
                      label: isEditing
                          ? 'Guardar alterações'
                          : 'Agendar reserva',
                      onPressed: actionState.isSubmitting || !canSubmit
                          ? null
                          : () => _handleSubmit(context, draft, isEditing),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickDateTime(BuildContext context, DateTime scheduledAt) async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: scheduledAt.isAfter(now) ? scheduledAt : now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (date == null || !context.mounted) {
      return;
    }
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(scheduledAt),
    );
    if (time == null || !context.mounted) {
      return;
    }
    final updated = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
    ref.read(reservationDraftProvider.notifier).updateScheduledAt(updated);
  }

  Future<void> _handleSubmit(
    BuildContext context,
    ReservationDraft? draft,
    bool isEditing,
  ) async {
    final hasRecurringNameField = draft?.recurringSeries != null;
    if (hasRecurringNameField) {
      final isValid = await FormFocusHelper.focusFirstInvalidOnSubmit(
        context: context,
        formKey: _formKey,
        orderedTargets: <FormFieldFocusTarget>[
          FormFieldFocusTarget(
            fieldKey: _seriesNameFieldKey,
            focusNode: _seriesNameFocusNode,
          ),
        ],
      );
      if (!isValid) {
        return;
      }
    }

    developer.log(
      'A submeter reserva (editar=$isEditing).',
      name: 'ClientReservationFormScreen',
    );
    if (isEditing && _editingReservation != null) {
      final updated = _buildUpdatedReservation(draft);
      if (updated == null) {
        return;
      }
      await ref
          .read(reservationActionProvider.notifier)
          .update(updated, draft: draft);
      if (!context.mounted) {
        return;
      }
      final failure = ref.read(reservationActionProvider).failure;
      if (failure == null) {
        await ref.read(reservationOverviewProvider.notifier).load();
        if (!context.mounted) {
          return;
        }
        final messenger = ScaffoldMessenger.of(context);
        Navigator.of(context).pop();
        messenger.showSnackBar(
          const SnackBar(content: Text('Reserva atualizada.')),
        );
      } else {
        _showActionFailure(context, failure);
      }
      return;
    }
    final created = await ref
        .read(reservationActionProvider.notifier)
        .create(draft);
    if (!context.mounted) {
      return;
    }
    if (created != null) {
      await ref.read(reservationOverviewProvider.notifier).load();
      if (!context.mounted) {
        return;
      }
      final messenger = ScaffoldMessenger.of(context);
      Navigator.of(context).pop();
      messenger.showSnackBar(const SnackBar(content: Text('Reserva criada.')));
    } else {
      final failure = ref.read(reservationActionProvider).failure;
      if (failure != null) {
        _showActionFailure(context, failure);
      } else {
        developer.log(
          'Reserva não criada e sem falha reportada.',
          name: 'ClientReservationFormScreen',
        );
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Não foi possível criar a reserva.')),
        );
      }
    }
  }

  void _showActionFailure(
    BuildContext context,
    ReservationActionFailure failure,
  ) {
    final message = switch (failure) {
      ReservationActionFailure.missingData =>
        'Preenche todos os campos para continuar.',
      ReservationActionFailure.failed => 'Não foi possível concluir a reserva.',
    };
    developer.log(
      'Falha ao submeter reserva: $failure.',
      name: 'ClientReservationFormScreen',
    );
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Reservation? _buildUpdatedReservation(ReservationDraft? draft) {
    final current = _editingReservation;
    if (current == null ||
        draft == null ||
        draft.pickup == null ||
        draft.destination == null ||
        draft.transportType == null) {
      return null;
    }
    return Reservation(
      id: current.id,
      clientId: current.clientId,
      scheduledAt: draft.scheduledAt,
      status: current.status,
      pickup: draft.pickup!,
      destination: draft.destination!,
      transportType: draft.transportType!,
      assignedDriverId: current.assignedDriverId,
      recurrence: current.recurrence,
      createdAt: current.createdAt,
      updatedAt: current.updatedAt,
    );
  }

  Future<void> _pickRecurringEndDate(
    BuildContext context, {
    required ReservationDraft? draft,
    required DateTime initialDate,
  }) async {
    if (draft == null) {
      return;
    }
    final startDate = DateTime(
      draft.scheduledAt.year,
      draft.scheduledAt.month,
      draft.scheduledAt.day,
    );
    final date = await showDatePicker(
      context: context,
      initialDate: initialDate.isAfter(startDate) ? initialDate : startDate,
      firstDate: startDate,
      lastDate: startDate.add(const Duration(days: _maxRecurringDurationDays)),
    );
    if (date == null) {
      return;
    }
    ref.read(reservationDraftProvider.notifier).updateRecurringEndDate(date);
  }

  bool _canSubmit(ReservationDraft? draft) {
    if (draft == null ||
        draft.pickup == null ||
        draft.destination == null ||
        draft.transportType == null) {
      return false;
    }
    final recurring = draft.recurringSeries;
    if (recurring == null) {
      return true;
    }
    if (recurring.name.trim().isEmpty ||
        recurring.name.trim().length < 2 ||
        recurring.name.trim().length > 80 ||
        recurring.daysOfWeek.isEmpty ||
        recurring.reminderOffsetsMinutes.isEmpty ||
        _legacyReminderOffsets(recurring).isNotEmpty) {
      return false;
    }
    final startDate = DateTime(
      draft.scheduledAt.year,
      draft.scheduledAt.month,
      draft.scheduledAt.day,
    );
    final endDate = DateTime(
      recurring.endDate.year,
      recurring.endDate.month,
      recurring.endDate.day,
    );
    if (endDate.isBefore(startDate)) {
      return false;
    }
    final maxDate = startDate.add(
      const Duration(days: _maxRecurringDurationDays),
    );
    return !endDate.isAfter(maxDate);
  }

  List<int> _legacyReminderOffsets(ReservationRecurringSeriesDraft recurring) {
    return recurring.reminderOffsetsMinutes
        .where((offset) => !ReminderOffsetPolicy.isWriteOffsetAllowed(offset))
        .toList(growable: false);
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(label, style: Theme.of(context).textTheme.titleMedium);
  }
}
