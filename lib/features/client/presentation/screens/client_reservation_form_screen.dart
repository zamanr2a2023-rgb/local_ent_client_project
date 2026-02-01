import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../app/ui/components/app_button.dart';
import '../../../trips/domain/entities/reservation.dart';
import '../../../trips/domain/entities/reservation_draft.dart';
import '../providers/reservation_action_provider.dart';
import '../providers/reservation_draft_provider.dart';
import '../providers/reservation_overview_provider.dart';

class ClientReservationFormScreen extends ConsumerStatefulWidget {
  const ClientReservationFormScreen({super.key});

  @override
  ConsumerState<ClientReservationFormScreen> createState() {
    return _ClientReservationFormScreenState();
  }
}

class _ClientReservationFormScreenState
    extends ConsumerState<ClientReservationFormScreen> {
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
        ref
            .read(reservationDraftProvider.notifier)
            .loadFromReservation(args);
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
  Widget build(BuildContext context) {
    final draft = ref.watch(reservationDraftProvider);
    final actionState = ref.watch(reservationActionProvider);
    final dateFormat = DateFormat.yMMMMd('pt_PT');
    final timeFormat = DateFormat.Hm('pt_PT');
    final scheduledAt = draft?.scheduledAt ?? DateTime.now();
    final isEditing = _editingReservation != null;
    final canSubmit = draft?.pickup != null &&
        draft?.destination != null &&
        draft?.transportType != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Editar reserva' : 'Nova reserva'),
      ),
      body: SafeArea(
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
                            Navigator.of(context).pushNamed(
                              '/client/reservations/pickup',
                            );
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
                              '/client/reservations/destination',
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
                            Navigator.of(context).pushNamed(
                              '/client/reservations/transport',
                            );
                          },
                  ),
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
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.copyWith(
                              color: Theme.of(context).colorScheme.error,
                            ),
                      ),
                    ),
                  AppPrimaryButton(
                    label:
                        isEditing ? 'Guardar alterações' : 'Agendar reserva',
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
    );
  }

  Future<void> _pickDateTime(
    BuildContext context,
    DateTime scheduledAt,
  ) async {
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
    developer.log(
      'A submeter reserva (editar=$isEditing).',
      name: 'ClientReservationFormScreen',
    );
    if (isEditing && _editingReservation != null) {
      final updated = _buildUpdatedReservation(draft);
      if (updated == null) {
        return;
      }
      await ref.read(reservationActionProvider.notifier).update(updated);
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
    final created =
        await ref.read(reservationActionProvider.notifier).create(draft);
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
      messenger.showSnackBar(
        const SnackBar(content: Text('Reserva criada.')),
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
          const SnackBar(
            content: Text('Não foi possível criar a reserva.'),
          ),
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
      ReservationActionFailure.failed =>
        'Não foi possível concluir a reserva.',
    };
    developer.log(
      'Falha ao submeter reserva: $failure.',
      name: 'ClientReservationFormScreen',
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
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
      createdAt: current.createdAt,
      updatedAt: current.updatedAt,
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: Theme.of(context).textTheme.titleMedium,
    );
  }
}
