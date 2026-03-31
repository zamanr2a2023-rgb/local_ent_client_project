import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../app/presentation/navigation/app_routes.dart';
import '../../../../app/presentation/widgets/settings_action_button.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../app/ui/components/app_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/admin_user.dart';
import '../providers/operational_reservation_clients_provider.dart';
import '../providers/operational_reservation_drivers_provider.dart';
import '../../../trips/application/providers/reservation_domain_providers.dart';
import '../../../trips/domain/entities/reservation.dart';
import '../../../trips/domain/entities/reservation_status.dart';
import '../../../trips/domain/services/reservation_policy.dart';
import '../providers/operational_reservations_provider.dart';

class OperationalReservationsScreen extends ConsumerWidget {
  const OperationalReservationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final reservationsAsync = ref.watch(operationalReservationsProvider);
    final reservationPolicy = ref.watch(reservationPolicyProvider);
    final clientsAsync = ref.watch(operationalReservationClientsProvider);
    final driversAsync = ref.watch(operationalReservationDriversProvider);
    final clientNames = _buildUserNameMap(clientsAsync.valueOrNull);
    final driverNames = _buildUserNameMap(driversAsync.valueOrNull);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l10n.operationalReservationsTitle),
        actions: [SettingsActionButton(tooltip: l10n.settingsAction)],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).pushNamed(AppRoutes.opsReservationsNew);
        },
        label: Text(l10n.operationalReservationsCreateAction),
        icon: const Icon(Icons.add),
      ),
      body: SafeArea(
        child: reservationsAsync.when(
          data: (reservations) => _OperationalReservationsBody(
            reservations: reservations,
            reservationPolicy: reservationPolicy,
            clientNames: clientNames,
            driverNames: driverNames,
          ),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) {
            developer.log(
              'Falha ao carregar reservas operacionais.',
              name: 'OperationalReservationsScreen',
              error: error,
              stackTrace: stackTrace,
            );
            return _OperationalReservationsErrorState(
              message: l10n.operationalReservationsLoadError,
              onRetry: () => ref.invalidate(operationalReservationsProvider),
            );
          },
        ),
      ),
    );
  }
}

Map<String, String> _buildUserNameMap(List<AdminUser>? users) {
  if (users == null || users.isEmpty) {
    return const <String, String>{};
  }
  return {
    for (final user in users)
      if (user.id.isNotEmpty) user.id: user.name,
  };
}

class _OperationalReservationsBody extends ConsumerWidget {
  const _OperationalReservationsBody({
    required this.reservations,
    required this.reservationPolicy,
    required this.clientNames,
    required this.driverNames,
  });

  final List<Reservation> reservations;
  final ReservationPolicy reservationPolicy;
  final Map<String, String> clientNames;
  final Map<String, String> driverNames;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    if (reservations.isEmpty) {
      return _OperationalReservationsEmptyState(
        title: l10n.operationalReservationsEmptyTitle,
        description: l10n.operationalReservationsEmptyDescription,
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(operationalReservationsProvider);
      },
      child: ListView.separated(
        padding: const EdgeInsets.all(AppSpacing.s24),
        itemBuilder: (context, index) {
          final reservation = reservations[index];
          final now = DateTime.now();
          final canEdit = reservationPolicy.canEdit(reservation, now);
          final canCancel = reservationPolicy.canCancel(reservation, now);
          return _OperationalReservationCard(
            reservation: reservation,
            clientName: clientNames[reservation.clientId],
            driverName: driverNames[reservation.assignedDriverId],
            canEdit: canEdit,
            canCancel: canCancel,
            onEdit: canEdit
                ? () {
                    Navigator.of(
                      context,
                    ).pushNamed(
                      AppRoutes.opsReservationsEdit,
                      arguments: reservation,
                    );
                  }
                : null,
            onCancel: canCancel
                ? () => _cancelReservation(context, ref, reservation)
                : null,
          );
        },
        separatorBuilder: (context, index) =>
            const SizedBox(height: AppSpacing.s12),
        itemCount: reservations.length,
      ),
    );
  }

  Future<void> _cancelReservation(
    BuildContext context,
    WidgetRef ref,
    Reservation reservation,
  ) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(l10n.operationalReservationsCancelDialogTitle),
          content: Text(l10n.operationalReservationsCancelDialogDescription),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.closeActionLabel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l10n.operationalReservationsCancelAction),
            ),
          ],
        );
      },
    );
    if (confirmed != true) {
      return;
    }
    developer.log(
      'A cancelar reserva operacional ${reservation.id}.',
      name: 'OperationalReservationsScreen',
      level: 1000,
    );
    try {
      await ref.read(cancelReservationProvider)(reservation);
      if (!context.mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.operationalReservationsCancelled)),
      );
    } catch (error, stackTrace) {
      developer.log(
        'Falha ao cancelar reserva operacional ${reservation.id}.',
        name: 'OperationalReservationsScreen',
        error: error,
        stackTrace: stackTrace,
      );
      if (!context.mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.operationalReservationsCancelError)),
      );
    }
  }
}

class _OperationalReservationCard extends StatelessWidget {
  const _OperationalReservationCard({
    required this.reservation,
    required this.clientName,
    required this.driverName,
    required this.canEdit,
    required this.canCancel,
    this.onEdit,
    this.onCancel,
  });

  final Reservation reservation;
  final String? clientName;
  final String? driverName;
  final bool canEdit;
  final bool canCancel;
  final VoidCallback? onEdit;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final dateTimeLabel = DateFormat.yMMMMd(locale).add_Hm().format(
      reservation.scheduledAt,
    );
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.s16),
        border: Border.all(color: AppColors.divider),
      ),
      padding: const EdgeInsets.all(AppSpacing.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.schedule_outlined, color: AppColors.icon),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      clientName ?? reservation.clientId,
                      style: AppTypography.title,
                    ),
                    const SizedBox(height: AppSpacing.s4),
                    Text(
                      '$dateTimeLabel • ${reservation.transportType.name}',
                      style: AppTypography.bodySmall,
                    ),
                  ],
                ),
              ),
              _StatusChip(status: _statusLabel(context, reservation.status)),
            ],
          ),
          const SizedBox(height: AppSpacing.s16),
          _ReservationLine(
            icon: Icons.drive_eta_outlined,
            text:
                driverName ??
                reservation.assignedDriverId ??
                'Motorista por atribuir',
          ),
          const SizedBox(height: AppSpacing.s8),
          _ReservationLine(
            icon: Icons.trip_origin,
            text: reservation.pickup.address,
          ),
          const SizedBox(height: AppSpacing.s8),
          _ReservationLine(
            icon: Icons.place_outlined,
            text: reservation.destination.address,
          ),
          const SizedBox(height: AppSpacing.s8),
          _ReservationLine(
            icon: Icons.category_outlined,
            text: reservation.transportType.name,
          ),
          if (canEdit || canCancel) ...[
            const SizedBox(height: AppSpacing.s16),
            Row(
              children: [
                if (canEdit)
                  TextButton.icon(
                    onPressed: onEdit,
                    icon: const Icon(Icons.edit_outlined),
                    label: Text(
                      AppLocalizations.of(
                        context,
                      ).operationalReservationsEditAction,
                    ),
                  ),
                if (canCancel)
                  TextButton.icon(
                    onPressed: onCancel,
                    icon: const Icon(Icons.cancel_outlined),
                    label: Text(
                      AppLocalizations.of(
                        context,
                      ).operationalReservationsCancelAction,
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  String _statusLabel(BuildContext context, ReservationStatus status) {
    final l10n = AppLocalizations.of(context);
    switch (status) {
      case ReservationStatus.scheduled:
        return l10n.reservationStatusScheduled;
      case ReservationStatus.pending:
        return l10n.reservationStatusPending;
      case ReservationStatus.confirmed:
        return l10n.reservationStatusConfirmed;
      case ReservationStatus.cancelled:
        return l10n.reservationStatusCancelled;
      case ReservationStatus.failed:
        return l10n.reservationStatusFailed;
      case ReservationStatus.completed:
        return l10n.reservationStatusCompleted;
    }
  }
}

class _ReservationLine extends StatelessWidget {
  const _ReservationLine({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: AppColors.icon),
        const SizedBox(width: AppSpacing.s8),
        Expanded(child: Text(text, style: AppTypography.body)),
      ],
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s8,
        vertical: AppSpacing.s4,
      ),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(status, style: AppTypography.bodySmall),
    );
  }
}

class _OperationalReservationsEmptyState extends StatelessWidget {
  const _OperationalReservationsEmptyState({
    required this.title,
    required this.description,
  });

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.s24),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style: AppTypography.title,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.s8),
            Text(
              description,
              style: AppTypography.body,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _OperationalReservationsErrorState extends StatelessWidget {
  const _OperationalReservationsErrorState({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.s24),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              style: AppTypography.body,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.s16),
            AppPrimaryButton(
              label: AppLocalizations.of(context).retryActionLabel,
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}
