import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/balance.dart';
import '../../../trips/domain/entities/trip.dart';
import '../../../trips/domain/entities/trip_state.dart';
import '../../../trips/presentation/providers/current_trip_provider.dart';
import '../providers/client_balance_provider.dart';

class ClientDashboardScreen extends ConsumerWidget {
  const ClientDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final balanceState = ref.watch(clientBalanceProvider);
    final currentTrip = ref.watch(currentTripProvider);
    final isBlocked = balanceState.maybeWhen(
      data: (balance) => balance?.isBlockedByDebtLimit ?? false,
      orElse: () => false,
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: AppColors.background,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {
              developer.log(
                'Navegar para configurações.',
                name: 'ClientDashboardScreen',
              );
              Navigator.of(context).pushNamed('/settings');
            },
            tooltip: l10n.settingsAction,
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.s24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _DashboardHeader(
                greeting: l10n.clientDashboardGreeting,
                balanceState: balanceState,
                onRetry: () => ref.invalidate(clientBalanceProvider),
              ),
              const SizedBox(height: AppSpacing.s16),
              if (currentTrip == null)
                _CurrentTripEmptyCard(
                  title: l10n.clientDashboardCurrentTripTitle,
                  description: l10n.clientDashboardCurrentTripEmpty,
                )
              else
                _CurrentTripCard(
                  title: l10n.clientDashboardCurrentTripTitle,
                  trip: currentTrip,
                  statusLabel: _tripStatusLabel(l10n, currentTrip.state),
                ),
              const SizedBox(height: AppSpacing.s16),
              if (isBlocked)
                _DebtWarningBanner(
                  title: l10n.clientDashboardDebtWarningTitle,
                  description: l10n.clientDashboardDebtWarningDescription,
                ),
              if (isBlocked) const SizedBox(height: AppSpacing.s16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: isBlocked
                      ? null
                      : () {
                          developer.log(
                            'CTA principal acionado.',
                            name: 'ClientDashboardScreen',
                          );
                          Navigator.of(
                            context,
                          ).pushNamed('/client/trip/destination');
                        },
                  child: Text(l10n.clientDashboardPrimaryCta),
                ),
              ),
              const SizedBox(height: AppSpacing.s12),
              Wrap(
                spacing: AppSpacing.s12,
                runSpacing: AppSpacing.s12,
                children: [
                  OutlinedButton(
                    onPressed: () {
                      developer.log(
                        'Aceder às viagens do cliente.',
                        name: 'ClientDashboardScreen',
                      );
                      Navigator.of(context).pushNamed('/client/trips');
                    },
                    child: Text(l10n.clientDashboardTripsCta),
                  ),
                  OutlinedButton(
                    onPressed: () {
                      developer.log(
                        'Aceder às reservas do cliente.',
                        name: 'ClientDashboardScreen',
                      );
                      Navigator.of(context).pushNamed('/client/reservations');
                    },
                    child: Text(l10n.clientDashboardReservationsCta),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader({
    required this.greeting,
    required this.balanceState,
    required this.onRetry,
  });

  final String greeting;
  final AsyncValue<Balance?> balanceState;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(greeting, style: AppTypography.headline),
        const SizedBox(height: AppSpacing.s16),
        _BalanceIndicator(balanceState: balanceState, onRetry: onRetry),
      ],
    );
  }
}

class _BalanceIndicator extends StatelessWidget {
  const _BalanceIndicator({required this.balanceState, required this.onRetry});

  final AsyncValue<Balance?> balanceState;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.s16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.s16),
        border: Border.all(color: AppColors.border),
      ),
      child: balanceState.when(
        loading: () => Row(
          children: [
            const SizedBox(
              height: AppSpacing.s24,
              width: AppSpacing.s24,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(width: AppSpacing.s12),
            Expanded(
              child: Text(
                l10n.clientDashboardBalanceLoading,
                style: AppTypography.body,
              ),
            ),
          ],
        ),
        error: (error, _) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.clientDashboardBalanceError, style: AppTypography.body),
            const SizedBox(height: AppSpacing.s12),
            OutlinedButton(
              onPressed: onRetry,
              child: Text(l10n.clientDashboardBalanceRetry),
            ),
          ],
        ),
        data: (balance) {
          if (balance == null) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.clientDashboardBalanceLabel,
                  style: AppTypography.caption,
                ),
                const SizedBox(height: AppSpacing.s8),
                Text(
                  l10n.clientDashboardBalanceEmpty,
                  style: AppTypography.body,
                ),
              ],
            );
          }
          final formattedBalance = _formatCurrency(
            context,
            balance.balanceAmount,
          );
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.clientDashboardBalanceLabel,
                style: AppTypography.caption,
              ),
              const SizedBox(height: AppSpacing.s8),
              Text(formattedBalance, style: AppTypography.headline),
            ],
          );
        },
      ),
    );
  }

  String _formatCurrency(BuildContext context, double value) {
    final locale = Localizations.localeOf(context).toString();
    return NumberFormat.simpleCurrency(locale: locale).format(value);
  }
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

class _CurrentTripCard extends StatelessWidget {
  const _CurrentTripCard({
    required this.title,
    required this.trip,
    required this.statusLabel,
  });

  final String title;
  final Trip trip;
  final String statusLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.s16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.s16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTypography.title),
          const SizedBox(height: AppSpacing.s8),
          Text(
            statusLabel,
            style: AppTypography.caption.copyWith(color: AppColors.brand),
          ),
          const SizedBox(height: AppSpacing.s12),
          Text(
            l10n.clientDashboardCurrentTripPickupLabel,
            style: AppTypography.caption,
          ),
          const SizedBox(height: AppSpacing.s4),
          Text(trip.pickup.address, style: AppTypography.body),
          const SizedBox(height: AppSpacing.s12),
          Text(
            l10n.clientDashboardCurrentTripDestinationLabel,
            style: AppTypography.caption,
          ),
          const SizedBox(height: AppSpacing.s4),
          Text(trip.destination.address, style: AppTypography.body),
        ],
      ),
    );
  }
}

class _CurrentTripEmptyCard extends StatelessWidget {
  const _CurrentTripEmptyCard({required this.title, required this.description});

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.s16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.s16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTypography.title),
          const SizedBox(height: AppSpacing.s8),
          Text(description, style: AppTypography.body),
        ],
      ),
    );
  }
}

class _DebtWarningBanner extends StatelessWidget {
  const _DebtWarningBanner({required this.title, required this.description});

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.s16),
      decoration: BoxDecoration(
        color: colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(AppSpacing.s12),
        border: Border.all(color: colorScheme.error),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.warning_amber_rounded, color: colorScheme.error),
          const SizedBox(width: AppSpacing.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.title.copyWith(
                    color: colorScheme.onErrorContainer,
                  ),
                ),
                const SizedBox(height: AppSpacing.s8),
                Text(
                  description,
                  style: AppTypography.body.copyWith(
                    color: colorScheme.onErrorContainer,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
