import 'dart:developer' as developer;
import '../../../../app/presentation/navigation/app_routes.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/presentation/widgets/settings_action_button.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../trips/domain/entities/trip.dart';
import '../../../trips/domain/entities/trip_state.dart';
import '../mappers/manager_unfulfilled_reason_presenter.dart';
import '../providers/manager_operational_trips_provider.dart';

class ManagerTripsScreen extends ConsumerWidget {
  const ManagerTripsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tripsState = ref.watch(managerOperationalTripsProvider);
    final controller = ref.read(managerOperationalTripsProvider.notifier);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Viagens Operacionais'),
        actions: const [SettingsActionButton(tooltip: 'Definições')],
      ),
      body: SafeArea(
        child: _buildBody(
          context: context,
          state: tripsState,
          onRefresh: controller.load,
          onLoadMore: controller.loadMore,
        ),
      ),
    );
  }

  Widget _buildBody({
    required BuildContext context,
    required ManagerOperationalTripsState state,
    required Future<void> Function() onRefresh,
    required Future<void> Function() onLoadMore,
  }) {
    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.errorMessage != null) {
      return _ErrorTripsState(onRetry: () => onRefresh());
    }
    if (state.trips.isEmpty) {
      return const _EmptyTripsState();
    }
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.separated(
        padding: const EdgeInsets.all(AppSpacing.s24),
        itemCount: state.trips.length + 1,
        separatorBuilder: (_, index) => index == state.trips.length - 1
            ? const SizedBox.shrink()
            : const SizedBox(height: AppSpacing.s12),
        itemBuilder: (context, index) {
          if (index == state.trips.length) {
            return _PaginationFooter(
              isLoadingMore: state.isLoadingMore,
              hasMore: state.hasMore,
              onLoadMore: onLoadMore,
            );
          }
          final trip = state.trips[index];
          return _TripCard(
            trip: trip,
            onTap: () {
              developer.log(
                'A abrir detalhe operacional ${trip.id}.',
                name: 'ManagerTripsScreen',
              );
              Navigator.of(
                context,
              ).pushNamed(AppRoutes.managerTripDetail(trip.id));
            },
          );
        },
      ),
    );
  }
}

class _PaginationFooter extends StatelessWidget {
  const _PaginationFooter({
    required this.isLoadingMore,
    required this.hasMore,
    required this.onLoadMore,
  });

  final bool isLoadingMore;
  final bool hasMore;
  final Future<void> Function() onLoadMore;

  @override
  Widget build(BuildContext context) {
    if (isLoadingMore) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: AppSpacing.s16),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (!hasMore) {
      return const SizedBox(height: AppSpacing.s4);
    }
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.s8),
      child: OutlinedButton(
        onPressed: () => onLoadMore(),
        child: const Text('Carregar mais'),
      ),
    );
  }
}

class _TripCard extends StatelessWidget {
  const _TripCard({required this.trip, required this.onTap});

  static const ManagerUnfulfilledReasonPresenter _reasonPresenter =
      ManagerUnfulfilledReasonPresenter();

  final Trip trip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final clientSupport = trip.clientSupport;
    final unfulfilledReason = trip.state == TripState.noDriversAvailable
        ? _reasonPresenter.present(trip.unfulfilledReason)
        : null;
    final supportContact = [
      if (clientSupport?.displayName.isNotEmpty ?? false)
        clientSupport!.displayName,
      if (clientSupport?.phone.isNotEmpty ?? false) clientSupport!.phone,
    ].join(' • ');

    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppSpacing.s12),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSpacing.s12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Viagem ${trip.id}',
                      style: AppTypography.title,
                    ),
                  ),
                  _StatusPill(label: _statusLabel(trip.state)),
                ],
              ),
              const SizedBox(height: AppSpacing.s8),
              Text(
                '${trip.pickup.address} → ${trip.destination.address}',
                style: AppTypography.bodySmall,
              ),
              if (supportContact.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.s8),
                Text(
                  'Cliente: $supportContact',
                  style: AppTypography.bodySmall,
                ),
              ],
              if ((trip.supportStatus ?? '').trim().isNotEmpty) ...[
                const SizedBox(height: AppSpacing.s8),
                Text(
                  'Estado suporte: ${trip.supportStatus}',
                  style: AppTypography.bodySmall,
                ),
              ],
              if ((trip.supportNote ?? '').trim().isNotEmpty) ...[
                const SizedBox(height: AppSpacing.s4),
                Text(
                  'Nota: ${trip.supportNote}',
                  style: AppTypography.bodySmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              if (unfulfilledReason != null) ...[
                const SizedBox(height: AppSpacing.s8),
                Text(
                  'Motivo: ${unfulfilledReason.label}',
                  style: AppTypography.bodySmall,
                ),
                if (unfulfilledReason.hasTechnicalCode) ...[
                  const SizedBox(height: AppSpacing.s4),
                  Text(
                    'Código técnico: ${unfulfilledReason.technicalCode}',
                    style: AppTypography.bodySmall,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _statusLabel(TripState state) {
    switch (state) {
      case TripState.requested:
        return 'Pedida';
      case TripState.driverAssignedWaitingAcceptance:
        return 'Aguarda aceitação';
      case TripState.driverAccepted:
        return 'Aceite';
      case TripState.driverDeclined:
        return 'Recusada';
      case TripState.noDriversAvailable:
        return 'Sem motoristas';
      case TripState.driverEnRoute:
        return 'A caminho';
      case TripState.driverArrived:
        return 'Chegada';
      case TripState.inTrip:
        return 'Em viagem';
      case TripState.arrivedDestination:
        return 'No destino';
      case TripState.extensionWindow:
        return 'Janela extensão';
      case TripState.completed:
        return 'Concluída';
      case TripState.chargeApplied:
        return 'Cobrada';
      case TripState.cancelledByClient:
        return 'Cancelada cliente';
      case TripState.cancelledByDriver:
        return 'Cancelada motorista';
      case TripState.noShow:
        return 'No-show';
    }
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s8,
        vertical: AppSpacing.s4,
      ),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppSpacing.s8),
      ),
      child: Text(label, style: AppTypography.bodySmall),
    );
  }
}

class _EmptyTripsState extends StatelessWidget {
  const _EmptyTripsState();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.s24),
        child: Text(
          'Sem viagens operacionais para apresentar.',
          style: AppTypography.body,
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

class _ErrorTripsState extends StatelessWidget {
  const _ErrorTripsState({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Não foi possível carregar as viagens operacionais.',
              style: AppTypography.body,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.s16),
            FilledButton(
              onPressed: onRetry,
              child: const Text('Tentar novamente'),
            ),
          ],
        ),
      ),
    );
  }
}
