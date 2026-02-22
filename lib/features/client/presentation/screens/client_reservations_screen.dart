import 'dart:developer' as developer;
import '../../../../app/presentation/navigation/app_routes.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/ui/components/app_button.dart';
import '../../../trips/domain/entities/reservation.dart';
import '../../../trips/domain/entities/reservation_overview.dart';
import '../../../trips/domain/entities/reservation_status.dart';
import '../providers/reservation_action_provider.dart';
import '../providers/reservation_overview_provider.dart';

class ClientReservationsScreen extends ConsumerWidget {
  const ClientReservationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(reservationOverviewProvider);
    final actionState = ref.watch(reservationActionProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reservas'),
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              developer.log(
                'A iniciar criação de reserva.',
                name: 'ClientReservationsScreen',
              );
              Navigator.of(context).pushNamed(AppRoutes.clientReservationsNew);
            },
          ),
        ],
      ),
      body: _buildBody(context, ref, state, actionState),
    );
  }

  Widget _buildBody(
    BuildContext context,
    WidgetRef ref,
    ReservationOverviewState state,
    ReservationActionState actionState,
  ) {
    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.errorMessage != null) {
      return _ErrorState(
        message: state.errorMessage!,
        onRetry: () => ref.read(reservationOverviewProvider.notifier).load(),
      );
    }
    if (state.upcoming.isEmpty && state.past.isEmpty) {
      return _EmptyState(
        onCreate: () {
          Navigator.of(context).pushNamed(AppRoutes.clientReservationsNew);
        },
      );
    }
    return RefreshIndicator(
      onRefresh: () => ref.read(reservationOverviewProvider.notifier).load(),
      child: CustomScrollView(
        slivers: <Widget>[
          if (state.upcoming.isNotEmpty)
            ..._buildReservationSectionSlivers(
              context: context,
              title: 'Próximas',
              reservations: state.upcoming,
              onEdit: (reservation) => _handleEdit(context, reservation),
              onCancel: actionState.isSubmitting
                  ? null
                  : (reservation) => _handleCancel(context, ref, reservation),
              includeTopPadding: true,
            ),
          if (state.past.isNotEmpty) ...<Widget>[
            if (state.upcoming.isNotEmpty)
              const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.s24)),
            ..._buildReservationSectionSlivers(
              context: context,
              title: 'Passadas',
              reservations: state.past,
              onEdit: null,
              onCancel: null,
              includeTopPadding: state.upcoming.isEmpty,
            ),
          ],
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.s24)),
        ],
      ),
    );
  }

  List<Widget> _buildReservationSectionSlivers({
    required BuildContext context,
    required String title,
    required List<ReservationOverview> reservations,
    required ValueChanged<Reservation>? onEdit,
    required ValueChanged<Reservation>? onCancel,
    required bool includeTopPadding,
  }) {
    return <Widget>[
      SliverPadding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.s24,
          includeTopPadding ? AppSpacing.s24 : 0,
          AppSpacing.s24,
          0,
        ),
        sliver: SliverToBoxAdapter(
          child: Text(title, style: Theme.of(context).textTheme.titleMedium),
        ),
      ),
      const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.s12)),
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s24),
        sliver: SliverList(
          delegate: SliverChildBuilderDelegate((context, index) {
            final overview = reservations[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.s16),
              child: _ReservationCard(
                overview: overview,
                onEdit: overview.canEdit ? onEdit : null,
                onCancel: overview.canCancel ? onCancel : null,
              ),
            );
          }, childCount: reservations.length),
        ),
      ),
    ];
  }

  void _handleEdit(BuildContext context, Reservation reservation) {
    developer.log(
      'A editar reserva ${reservation.id}.',
      name: 'ClientReservationsScreen',
    );
    Navigator.of(
      context,
    ).pushNamed(AppRoutes.clientReservationsEdit, arguments: reservation);
  }

  Future<void> _handleCancel(
    BuildContext context,
    WidgetRef ref,
    Reservation reservation,
  ) async {
    final isRecurringSeries = reservation.recurrence != null;
    final shouldCancel = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(
            isRecurringSeries
                ? 'Cancelar série recorrente?'
                : 'Cancelar reserva?',
          ),
          content: Text(
            isRecurringSeries
                ? 'As próximas ocorrências desta série serão canceladas. '
                      'As reservas passadas mantêm-se no histórico.'
                : 'A reserva será cancelada e ficará no histórico.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Manter'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(
                isRecurringSeries ? 'Cancelar série' : 'Cancelar reserva',
              ),
            ),
          ],
        );
      },
    );
    if (shouldCancel != true) {
      return;
    }
    developer.log(
      'A cancelar reserva ${reservation.id}.',
      name: 'ClientReservationsScreen',
    );
    final updated = await ref
        .read(reservationActionProvider.notifier)
        .cancel(reservation);
    if (updated != null && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(
        SnackBar(
          content: Text(
            isRecurringSeries
                ? 'Série recorrente cancelada.'
                : 'Reserva cancelada.',
          ),
        ),
      );
      await ref.read(reservationOverviewProvider.notifier).load();
    }
  }
}

class _ReservationCard extends StatelessWidget {
  const _ReservationCard({
    required this.overview,
    required this.onEdit,
    required this.onCancel,
  });

  final ReservationOverview overview;
  final ValueChanged<Reservation>? onEdit;
  final ValueChanged<Reservation>? onCancel;

  @override
  Widget build(BuildContext context) {
    final reservation = overview.reservation;
    final dateFormat = DateFormat.yMMMMd('pt_PT');
    final timeFormat = DateFormat.Hm('pt_PT');
    final statusLabel = _statusLabel(reservation.status);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.s16),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  '${dateFormat.format(reservation.scheduledAt)} · '
                  '${timeFormat.format(reservation.scheduledAt)}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              _StatusPill(label: statusLabel),
            ],
          ),
          const SizedBox(height: AppSpacing.s12),
          _LocationRow(label: 'Recolha', address: reservation.pickup.address),
          const SizedBox(height: AppSpacing.s8),
          _LocationRow(
            label: 'Destino',
            address: reservation.destination.address,
          ),
          const SizedBox(height: AppSpacing.s12),
          Text(
            'Transporte: ${reservation.transportType.name}',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          if (reservation.recurrence != null) ...<Widget>[
            const SizedBox(height: AppSpacing.s8),
            Text(
              'Série: ${reservation.recurrence!.seriesName}',
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
            ),
          ],
          if (onEdit != null || onCancel != null) ...<Widget>[
            const SizedBox(height: AppSpacing.s16),
            Wrap(
              spacing: AppSpacing.s12,
              children: <Widget>[
                if (onEdit != null)
                  OutlinedButton(
                    onPressed: () => onEdit?.call(reservation),
                    child: const Text('Editar'),
                  ),
                if (onCancel != null)
                  TextButton(
                    onPressed: () => onCancel?.call(reservation),
                    child: const Text('Cancelar'),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  String _statusLabel(ReservationStatus status) {
    switch (status) {
      case ReservationStatus.scheduled:
        return 'Agendada';
      case ReservationStatus.pending:
        return 'Pendente';
      case ReservationStatus.confirmed:
        return 'Confirmada';
      case ReservationStatus.cancelled:
        return 'Cancelada';
      case ReservationStatus.failed:
        return 'Falhada';
      case ReservationStatus.completed:
        return 'Concluída';
    }
  }
}

class _LocationRow extends StatelessWidget {
  const _LocationRow({required this.label, required this.address});

  final String label;
  final String address;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SizedBox(
          width: 80,
          child: Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
          ),
        ),
        const SizedBox(width: AppSpacing.s8),
        Expanded(
          child: Text(address, style: Theme.of(context).textTheme.bodyMedium),
        ),
      ],
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s12,
        vertical: AppSpacing.s4,
      ),
      decoration: BoxDecoration(
        color: AppColors.overlay,
        borderRadius: BorderRadius.circular(AppSpacing.s12),
      ),
      child: Text(label, style: Theme.of(context).textTheme.labelMedium),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.s24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Icon(
            Icons.event_available,
            size: AppSpacing.s48,
            color: AppColors.textSecondary,
          ),
          const SizedBox(height: AppSpacing.s16),
          Text(
            'Ainda não há reservas.',
            style: Theme.of(context).textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.s8),
          Text(
            'Agenda uma viagem para planear o teu dia.',
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.s24),
          AppPrimaryButton(label: 'Criar reserva', onPressed: onCreate),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.s24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Icon(
            Icons.error_outline,
            size: AppSpacing.s48,
            color: AppColors.textSecondary,
          ),
          const SizedBox(height: AppSpacing.s16),
          Text(
            message,
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.s16),
          AppPrimaryButton(label: 'Tentar novamente', onPressed: onRetry),
        ],
      ),
    );
  }
}
