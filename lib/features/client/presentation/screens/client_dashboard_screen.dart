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
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final balanceState = ref.watch(clientBalanceProvider);
    final currentTrip = ref.watch(currentTripProvider);

    final isBlocked = balanceState.maybeWhen(
      data: (balance) => balance?.isBlockedByDebtLimit ?? false,
      orElse: () => false,
    );

    Future<void> onRefresh() async {
      // Conservative refresh approach that won’t assume provider types.
      ref.invalidate(clientBalanceProvider);
      ref.invalidate(currentTripProvider);
      await Future<void>.delayed(const Duration(milliseconds: 250));
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: onRefresh,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverAppBar.large(
                pinned: true,
                backgroundColor: AppColors.background,
                surfaceTintColor: Colors.transparent,
                title: Text(l10n.clientDashboardGreeting),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.settings_outlined),
                    tooltip: l10n.settingsAction,
                    onPressed: () {
                      developer.log(
                        'Navegar para configurações.',
                        name: 'ClientDashboardScreen',
                      );
                      Navigator.of(context).pushNamed('/settings');
                    },
                  ),
                  const SizedBox(width: AppSpacing.s8),
                ],
              ),

              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.s24,
                  AppSpacing.s8,
                  AppSpacing.s24,
                  AppSpacing.s24,
                ),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    _BalanceCard(
                      balanceState: balanceState,
                      onRetry: () => ref.invalidate(clientBalanceProvider),
                    ),
                    const SizedBox(height: AppSpacing.s16),

                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      switchInCurve: Curves.easeOut,
                      switchOutCurve: Curves.easeIn,
                      child: currentTrip == null
                          ? _CurrentTripEmptyCard(
                              key: const ValueKey('empty'),
                              title: l10n.clientDashboardCurrentTripTitle,
                              description: l10n.clientDashboardCurrentTripEmpty,
                            )
                          : _CurrentTripCard(
                              key: const ValueKey('active'),
                              title: l10n.clientDashboardCurrentTripTitle,
                              trip: currentTrip,
                              statusLabel:
                                  _tripStatusLabel(l10n, currentTrip.state),
                            ),
                    ),

                    const SizedBox(height: AppSpacing.s16),

                    if (isBlocked) ...[
                      _DebtWarningCard(
                        title: l10n.clientDashboardDebtWarningTitle,
                        description: l10n.clientDashboardDebtWarningDescription,
                      ),
                      const SizedBox(height: AppSpacing.s16),
                    ],

                    _QuickActions(
                      tripsLabel: l10n.clientDashboardTripsCta,
                      reservationsLabel: l10n.clientDashboardReservationsCta,
                      onTrips: () {
                        developer.log(
                          'Aceder às viagens do cliente.',
                          name: 'ClientDashboardScreen',
                        );
                        Navigator.of(context).pushNamed('/client/trips');
                      },
                      onReservations: () {
                        developer.log(
                          'Aceder às reservas do cliente.',
                          name: 'ClientDashboardScreen',
                        );
                        Navigator.of(context).pushNamed('/client/reservations');
                      },
                    ),

                    // Add extra bottom padding so the scroll content doesn’t hide behind the pinned CTA bar.
                    const SizedBox(height: AppSpacing.s72),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),

      // Pinned primary CTA (modern, predictable, ergonomic)
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.s16,
            AppSpacing.s12,
            AppSpacing.s16,
            AppSpacing.s12,
          ),
          decoration: BoxDecoration(
            color: AppColors.background,
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: double.infinity,
                child: FilledButton(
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
              if (isBlocked) ...[
                const SizedBox(height: AppSpacing.s8),
                Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      size: 18,
                      color: colorScheme.error,
                    ),
                    const SizedBox(width: AppSpacing.s8),
                    Expanded(
                      child: Text(
                        l10n.clientDashboardDebtWarningTitle,
                        style: AppTypography.caption.copyWith(
                          color: colorScheme.error,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.balanceState, required this.onRetry});

  final AsyncValue<Balance?> balanceState;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      elevation: 0,
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.s16),
        side: BorderSide(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s16),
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
              Row(
                children: [
                  Icon(Icons.error_outline, color: colorScheme.error),
                  const SizedBox(width: AppSpacing.s8),
                  Expanded(
                    child: Text(
                      l10n.clientDashboardBalanceError,
                      style: AppTypography.body,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s12),
              Align(
                alignment: Alignment.centerLeft,
                child: FilledButton.tonal(
                  onPressed: onRetry,
                  child: Text(l10n.clientDashboardBalanceRetry),
                ),
              ),
            ],
          ),
          data: (balance) {
            final label = l10n.clientDashboardBalanceLabel;

            if (balance == null) {
              return _BalanceContent(
                label: label,
                value: l10n.clientDashboardBalanceEmpty,
                valueStyle: AppTypography.body,
                icon: Icons.account_balance_wallet_outlined,
              );
            }

            final formatted = _formatCurrency(context, balance.balanceAmount);
            return _BalanceContent(
              label: label,
              value: formatted,
              valueStyle: AppTypography.headline,
              icon: Icons.account_balance_wallet_outlined,
            );
          },
        ),
      ),
    );
  }

  static String _formatCurrency(BuildContext context, double value) {
    final locale = Localizations.localeOf(context).toString();
    return NumberFormat.simpleCurrency(locale: locale).format(value);
  }
}

class _BalanceContent extends StatelessWidget {
  const _BalanceContent({
    required this.label,
    required this.value,
    required this.valueStyle,
    required this.icon,
  });

  final String label;
  final String value;
  final TextStyle valueStyle;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          height: 44,
          width: 44,
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(AppSpacing.s12),
            border: Border.all(color: AppColors.border),
          ),
          child: Icon(icon),
        ),
        const SizedBox(width: AppSpacing.s12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: AppTypography.caption),
              const SizedBox(height: AppSpacing.s6),
              Text(value, style: valueStyle),
            ],
          ),
        ),
      ],
    );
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
    super.key,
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

    return Card(
      elevation: 0,
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.s16),
        side: BorderSide(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(title, style: AppTypography.title)),
                Chip(
                  label: Text(
                    statusLabel,
                    style: AppTypography.caption.copyWith(
                      color: AppColors.brand,
                    ),
                  ),
                  side: BorderSide(color: AppColors.border),
                  backgroundColor: AppColors.background,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s12),
            _AddressRow(
              label: l10n.clientDashboardCurrentTripPickupLabel,
              address: trip.pickup.address,
              icon: Icons.my_location_outlined,
            ),
            const SizedBox(height: AppSpacing.s12),
            _AddressRow(
              label: l10n.clientDashboardCurrentTripDestinationLabel,
              address: trip.destination.address,
              icon: Icons.location_on_outlined,
            ),
          ],
        ),
      ),
    );
  }
}

class _AddressRow extends StatelessWidget {
  const _AddressRow({
    required this.label,
    required this.address,
    required this.icon,
  });

  final String label;
  final String address;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18),
        const SizedBox(width: AppSpacing.s8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: AppTypography.caption),
              const SizedBox(height: AppSpacing.s4),
              Text(address, style: AppTypography.body),
            ],
          ),
        ),
      ],
    );
  }
}

class _CurrentTripEmptyCard extends StatelessWidget {
  const _CurrentTripEmptyCard({
    super.key,
    required this.title,
    required this.description,
  });

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.s16),
        side: BorderSide(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 44,
              width: 44,
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(AppSpacing.s12),
                border: Border.all(color: AppColors.border),
              ),
              child: const Icon(Icons.directions_car_filled_outlined),
            ),
            const SizedBox(width: AppSpacing.s12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTypography.title),
                  const SizedBox(height: AppSpacing.s6),
                  Text(description, style: AppTypography.body),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DebtWarningCard extends StatelessWidget {
  const _DebtWarningCard({required this.title, required this.description});

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      elevation: 0,
      color: colorScheme.errorContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.s16),
        side: BorderSide(color: colorScheme.error),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s16),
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
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions({
    required this.tripsLabel,
    required this.reservationsLabel,
    required this.onTrips,
    required this.onReservations,
  });

  final String tripsLabel;
  final String reservationsLabel;
  final VoidCallback onTrips;
  final VoidCallback onReservations;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: FilledButton.tonalIcon(
            onPressed: onTrips,
            icon: const Icon(Icons.history),
            label: Text(
              tripsLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              softWrap: false,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.s12),
        Expanded(
          child: FilledButton.tonalIcon(
            onPressed: onReservations,
            icon: const Icon(Icons.event_outlined),
            label: Text(
              reservationsLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              softWrap: false,
            ),
          ),
        ),
      ],
    );
  }
}
