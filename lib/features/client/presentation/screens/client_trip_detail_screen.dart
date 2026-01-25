import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../trips/domain/entities/trip_state.dart';
import '../../../trips/domain/providers/trips_domain_providers.dart';
import '../providers/client_trip_detail_provider.dart';

class ClientTripDetailScreen extends ConsumerWidget {
  const ClientTripDetailScreen({
    super.key,
    required this.tripId,
  });

  final String tripId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final tripState = ref.watch(clientTripDetailProvider(tripId));
    return Scaffold(
      appBar: AppBar(title: Text(l10n.clientTripDetailTitle)),
      body: tripState.when(
        data: (trip) {
          if (trip == null) {
            return _EmptyState(
              title: l10n.clientTripDetailMissingTitle,
              description: l10n.clientTripDetailMissingBody,
            );
          }
          final summary = ref.watch(buildClientTripSummaryProvider)(trip);
          final dateLabel = _tripDateLabel(
            summary?.date,
            l10n,
          );
          final statusLabel = _tripStatusLabel(l10n, trip.state);
          final currencyFormat =
              NumberFormat.currency(locale: 'pt_PT', symbol: '€');
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.s24),
            children: <Widget>[
              _DetailCard(
                title: dateLabel,
                status: statusLabel,
                pickup: trip.pickup.address,
                destination: trip.destination.address,
                finalCost: summary?.finalCostCents == null
                    ? null
                    : currencyFormat.format(summary!.finalCostCents! / 100),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) {
          developer.log(
            'Erro ao carregar detalhe da viagem $tripId: $error',
            name: 'ClientTripDetailScreen',
            stackTrace: stackTrace,
          );
          return _ErrorState(
            message: l10n.clientTripDetailError,
            onRetry: () => ref.invalidate(clientTripDetailProvider(tripId)),
          );
        },
      ),
    );
  }

  String _tripDateLabel(DateTime? date, AppLocalizations l10n) {
    if (date == null) {
      return l10n.clientTripsDateUnknown;
    }
    final dateFormat = DateFormat.yMMMMd('pt_PT');
    final timeFormat = DateFormat.Hm('pt_PT');
    return '${dateFormat.format(date)} · ${timeFormat.format(date)}';
  }

  String _tripStatusLabel(AppLocalizations l10n, TripState state) {
    switch (state) {
      case TripState.requested:
        return l10n.clientDashboardCurrentTripStatusRequested;
      case TripState.driverAssigned:
        return l10n.clientDashboardCurrentTripStatusDriverAssigned;
      case TripState.driverAccepted:
        return l10n.clientDashboardCurrentTripStatusDriverAccepted;
      case TripState.driverDeclined:
        return l10n.clientDashboardCurrentTripStatusDriverDeclined;
      case TripState.driverEnRoute:
        return l10n.clientDashboardCurrentTripStatusDriverEnRoute;
      case TripState.driverArrived:
        return l10n.clientDashboardCurrentTripStatusDriverArrived;
      case TripState.inTrip:
        return l10n.clientDashboardCurrentTripStatusInTrip;
      case TripState.arrivedDestination:
        return l10n.clientDashboardCurrentTripStatusArrivedDestination;
      case TripState.extensionWindow:
        return l10n.clientDashboardCurrentTripStatusExtensionWindow;
      case TripState.completed:
        return l10n.clientDashboardCurrentTripStatusCompleted;
      case TripState.chargeApplied:
        return l10n.clientDashboardCurrentTripStatusChargeApplied;
    }
  }
}

class _DetailCard extends StatelessWidget {
  const _DetailCard({
    required this.title,
    required this.status,
    required this.pickup,
    required this.destination,
    required this.finalCost,
  });

  final String title;
  final String status;
  final String pickup;
  final String destination;
  final String? finalCost;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s20),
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
                  title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              _StatusPill(label: status),
            ],
          ),
          const SizedBox(height: AppSpacing.s16),
          _DetailRow(
            label: l10n.clientTripsPickupLabel,
            value: pickup,
          ),
          const SizedBox(height: AppSpacing.s12),
          _DetailRow(
            label: l10n.clientTripsDestinationLabel,
            value: destination,
          ),
          if (finalCost != null) ...<Widget>[
            const SizedBox(height: AppSpacing.s16),
            Text(
              '${l10n.clientTripsFinalCostLabel}: $finalCost',
              style: AppTypography.body,
            ),
          ],
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: Theme.of(context)
              .textTheme
              .bodySmall
              ?.copyWith(color: AppColors.subtitle),
        ),
        const SizedBox(height: AppSpacing.s4),
        Text(value, style: AppTypography.body),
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
        vertical: AppSpacing.s6,
      ),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppSpacing.s12),
      ),
      child: Text(
        label,
        style: Theme.of(context)
            .textTheme
            .bodySmall
            ?.copyWith(color: AppColors.primary),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.title, required this.description});

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(title, style: AppTypography.title),
            const SizedBox(height: AppSpacing.s8),
            Text(description, style: AppTypography.body),
          ],
        ),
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
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.s16),
            ElevatedButton(
              onPressed: onRetry,
              child: Text(AppLocalizations.of(context).authErrorRetry),
            ),
          ],
        ),
      ),
    );
  }
}
