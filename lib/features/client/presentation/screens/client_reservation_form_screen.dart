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
import '../../../../l10n/app_localizations.dart';
import '../mappers/reservation_copy_presenter.dart';
import '../../../trips/domain/entities/reservation.dart';
import '../../../trips/domain/entities/reservation_draft.dart';
import '../../../trips/domain/entities/reservation_recurring_series_draft.dart';
import '../providers/reservation_action_provider.dart';
import '../providers/reservation_draft_provider.dart';
import '../providers/reservation_overview_provider.dart';

const _maxRecurringDurationDays = 90;
const _reminderOptionsMinutes = <int>[10, 15, 30, 45, 60];

class ClientReservationFormScreen extends ConsumerStatefulWidget {
  const ClientReservationFormScreen({super.key});

  @override
  ConsumerState<ClientReservationFormScreen> createState() {
    return _ClientReservationFormScreenState();
  }
}

class _ClientReservationFormScreenState
    extends ConsumerState<ClientReservationFormScreen> {
  static const ReservationCopyPresenter _copyPresenter =
      ReservationCopyPresenter();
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
    final l10n = AppLocalizations.of(context);
    final draft = ref.watch(reservationDraftProvider);
    final actionState = ref.watch(reservationActionProvider);
    final dateFormat = DateFormat.yMMMMd(l10n.localeName);
    final timeFormat = DateFormat.Hm(l10n.localeName);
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
        title: Text(
          isEditing
              ? l10n.clientReservationFormEditTitle
              : l10n.clientReservationFormCreateTitle,
        ),
        actions: [
          TextButton(
            onPressed: () {
              developer.log(
                'Aceder à lista de reservas a partir do formulário.',
                name: 'ClientReservationFormScreen',
              );
              Navigator.of(context).pushNamed(AppRoutes.clientReservations);
            },
            child: Text(l10n.clientReservationFormViewReservationsAction),
          ),
        ],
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
                    _SectionTitle(
                      label: l10n.clientReservationFormDetailsSection,
                    ),
                    const SizedBox(height: AppSpacing.s8),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.calendar_today_outlined),
                      title: Text(l10n.clientReservationFormDateTimeLabel),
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
                      title: Text(l10n.clientTripsPickupLabel),
                      subtitle: Text(
                        draft?.pickup?.address ??
                            l10n.clientReservationFormPickupPlaceholder,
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
                      title: Text(l10n.clientTripsDestinationLabel),
                      subtitle: Text(
                        draft?.destination?.address ??
                            l10n.clientReservationFormDestinationPlaceholder,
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
                      title: Text(l10n.clientTripTransportTitle),
                      subtitle: Text(
                        draft?.transportType?.name ??
                            l10n.clientReservationFormTransportPlaceholder,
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
                    _SectionTitle(
                      label: l10n.clientReservationFormRecurrenceSection,
                    ),
                    const SizedBox(height: AppSpacing.s8),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        l10n.clientReservationFormRecurringToggleTitle,
                      ),
                      subtitle: Text(
                        isEditingRecurring
                            ? l10n.clientReservationFormRecurringEditingDescription
                            : l10n.clientReservationFormRecurringDescription,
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
                        decoration: InputDecoration(
                          labelText: l10n.clientReservationFormSeriesNameLabel,
                          hintText: l10n.clientReservationFormSeriesNameHint,
                        ),
                        textInputAction: TextInputAction.next,
                        validator: AppValidators.compose([
                          AppValidators.requiredTrimmed(
                            message: l10n
                                .clientReservationFormSeriesNameRequiredError,
                          ),
                          AppValidators.minLength(
                            min: 2,
                            message:
                                l10n.clientReservationFormSeriesNameMinError,
                          ),
                          AppValidators.maxLength(
                            max: 80,
                            message:
                                l10n.clientReservationFormSeriesNameMaxError,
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
                        title: Text(l10n.clientReservationFormWeekdaysLabel),
                        subtitle: Wrap(
                          spacing: AppSpacing.s8,
                          runSpacing: AppSpacing.s8,
                          children: List<Widget>.generate(7, (index) {
                            final weekday = index + 1;
                            final selected = recurringSeries.daysOfWeek
                                .contains(
                                  weekday,
                                );
                            return FilterChip(
                              label: Text(
                                _copyPresenter.weekdayShortLabel(l10n, weekday),
                              ),
                              selected: selected,
                              onSelected: actionState.isSubmitting
                                  ? null
                                  : (_) {
                                      ref
                                          .read(
                                            reservationDraftProvider.notifier,
                                          )
                                          .toggleRecurringDayOfWeek(weekday);
                                    },
                            );
                          }).toList(),
                        ),
                      ),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.event_outlined),
                        title: Text(
                          l10n.clientReservationFormSeriesEndDateLabel,
                        ),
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
                        title: Text(
                          l10n.clientReservationFormReminderOffsetsLabel,
                        ),
                        subtitle: Wrap(
                          spacing: AppSpacing.s8,
                          runSpacing: AppSpacing.s8,
                          children: _reminderOptionsMinutes.map((offset) {
                            final selected = recurringSeries
                                .reminderOffsetsMinutes
                                .contains(offset);
                            return FilterChip(
                              label: Text(
                                l10n.clientReservationFormReminderOffsetLabel(
                                  offset,
                                ),
                              ),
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
                          l10n.clientReservationFormReminderLegacyWarning,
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
                                  label: Text(
                                    l10n.clientReservationFormReminderLegacyChipLabel(
                                      offset,
                                    ),
                                  ),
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
                        title: Text(
                          l10n.clientReservationFormNotifyAtStartTitle,
                        ),
                        subtitle: Text(
                          l10n.clientReservationFormNotifyAtStartDescription,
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
                        l10n.clientReservationFormTimeZoneLabel(
                          recurringSeries.timeZone,
                        ),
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
                          l10n.clientReservationFormMissingDataError,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: Theme.of(context).colorScheme.error,
                              ),
                        ),
                      ),
                    AppPrimaryButton(
                      label: isEditing
                          ? l10n.clientReservationFormSaveAction
                          : l10n.clientReservationFormCreateAction,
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
      final l10n = AppLocalizations.of(context);
      final failure = ref.read(reservationActionProvider).failure;
      if (failure == null) {
        await ref.read(reservationOverviewProvider.notifier).load();
        if (!context.mounted) {
          return;
        }
        final messenger = ScaffoldMessenger.of(context);
        Navigator.of(context).pop();
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.clientReservationFormUpdateSuccess)),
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
      final l10n = AppLocalizations.of(context);
      final messenger = ScaffoldMessenger.of(context);
      Navigator.of(context).pop();
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.clientReservationFormCreateSuccess)),
      );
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
          SnackBar(
            content: Text(
              AppLocalizations.of(
                context,
              ).clientReservationFormCreateFallbackError,
            ),
          ),
        );
      }
    }
  }

  void _showActionFailure(
    BuildContext context,
    ReservationActionFailure failure,
  ) {
    final l10n = AppLocalizations.of(context);
    final message = switch (failure) {
      ReservationActionFailure.missingData =>
        l10n.clientReservationFormMissingDataError,
      ReservationActionFailure.failed => l10n.clientReservationFormSubmitFailed,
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
