import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../app/presentation/widgets/settings_action_button.dart';
import '../../../../app/ui/components/contextual_state_view.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../trips/domain/entities/trip.dart';
import '../../../trips/domain/entities/trip_date_range.dart';
import '../../../trips/domain/entities/trip_state.dart';
import '../providers/driver_trips_overview_provider.dart';

class DriverTripsScreen extends ConsumerWidget {
  const DriverTripsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(driverTripsOverviewProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.driverTripsTitle),
        actions: [
          SettingsActionButton(tooltip: l10n.settingsAction),
        ],
      ),
      body: _buildBody(context, ref, state),
    );
  }

  Widget _buildBody(
    BuildContext context,
    WidgetRef ref,
    DriverTripsOverviewState state,
  ) {
    if (state.isLoading) {
      return ContextualStateView(
        title: 'A carregar viagens',
        message: 'A reunir as viagens do período selecionado.',
        showLoader: true,
        primaryActionLabel: AppLocalizations.of(context).driverTripsRetry,
        onPrimaryAction: () =>
            ref.read(driverTripsOverviewProvider.notifier).load(),
      );
    }
    if (state.errorMessage != null) {
      return _ErrorState(
        message: state.errorMessage!,
        onRetry: () => ref.read(driverTripsOverviewProvider.notifier).load(),
      );
    }
    return RefreshIndicator(
      onRefresh: () => ref.read(driverTripsOverviewProvider.notifier).load(),
      child: CustomScrollView(
        slivers: <Widget>[
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.s24,
              AppSpacing.s24,
              AppSpacing.s24,
              0,
            ),
            sliver: SliverToBoxAdapter(
              child: Column(
                children: <Widget>[
                  _FiltersSection(state: state),
                  const SizedBox(height: AppSpacing.s24),
                ],
              ),
            ),
          ),
          if (state.trips.isEmpty)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.s24,
                0,
                AppSpacing.s24,
                AppSpacing.s24,
              ),
              sliver: SliverToBoxAdapter(
                child: _EmptyState(
                  title: AppLocalizations.of(context).driverTripsEmptyTitle,
                  description: AppLocalizations.of(
                    context,
                  ).driverTripsEmptyBody,
                  actionLabel: 'Ver pedidos disponíveis',
                  onAction: () =>
                      Navigator.of(context).pushNamed('/driver/home'),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.s24,
                0,
                AppSpacing.s24,
                AppSpacing.s24,
              ),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final trip = state.trips[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.s16),
                      child: _TripCard(trip: trip),
                    );
                  },
                  childCount: state.trips.length,
                ),
              ),
            ),
          if (state.trips.isNotEmpty)
            SliverToBoxAdapter(
              child: _PaginationFooter(
                isLoadingMore: state.isLoadingMore,
                hasMore: state.hasMore,
                onLoadMore: () =>
                    ref.read(driverTripsOverviewProvider.notifier).loadMore(),
              ),
            ),
        ],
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
  final VoidCallback onLoadMore;

  @override
  Widget build(BuildContext context) {
    if (isLoadingMore) {
      return Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.s24,
          0,
          AppSpacing.s24,
          AppSpacing.s24,
        ),
        child: Column(
          children: const [
            SizedBox(
              width: AppSpacing.s24,
              height: AppSpacing.s24,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(height: AppSpacing.s8),
            Text(
              'A carregar mais viagens...',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }
    if (!hasMore) {
      return const SizedBox(height: AppSpacing.s24);
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s24,
        0,
        AppSpacing.s24,
        AppSpacing.s24,
      ),
      child: OutlinedButton(
        onPressed: onLoadMore,
        child: const Text('Carregar mais'),
      ),
    );
  }
}

class _FiltersSection extends ConsumerWidget {
  const _FiltersSection({required this.state});

  final DriverTripsOverviewState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final controller = ref.read(driverTripsOverviewProvider.notifier);
    final dateRangeLabel = _dateRangeLabel(l10n, state.dateRange);
    final isToday = _isTodayRange(state.dateRange);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          l10n.driverTripsFiltersTitle,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: AppSpacing.s12),
        Wrap(
          spacing: AppSpacing.s8,
          runSpacing: AppSpacing.s8,
          children: <Widget>[
            ChoiceChip(
              label: Text(l10n.driverTripsFilterToday),
              selected: isToday,
              onSelected: (_) => controller.resetToToday(),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.s16),
        Row(
          children: <Widget>[
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _pickDateRange(context, controller),
                icon: const Icon(Icons.date_range),
                label: Text(dateRangeLabel),
              ),
            ),
            if (!isToday) ...<Widget>[
              const SizedBox(width: AppSpacing.s8),
              TextButton(
                onPressed: controller.resetToToday,
                child: Text(l10n.driverTripsFilterResetToday),
              ),
            ],
          ],
        ),
      ],
    );
  }

  Future<void> _pickDateRange(
    BuildContext context,
    DriverTripsOverviewController controller,
  ) async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 5),
      locale: Localizations.localeOf(context),
    );
    if (picked != null) {
      developer.log(
        'Intervalo de datas selecionado: ${picked.start} - ${picked.end}.',
        name: 'DriverTripsScreen',
      );
      await controller.updateDateRange(
        TripDateRange(
          start: picked.start,
          end: DateTime(
            picked.end.year,
            picked.end.month,
            picked.end.day,
            23,
            59,
          ),
        ),
      );
    }
  }

  String _dateRangeLabel(AppLocalizations l10n, TripDateRange range) {
    final format = DateFormat.yMMMMd('pt_PT');
    return '${format.format(range.start!)} - ${format.format(range.end!)}';
  }

  bool _isTodayRange(TripDateRange range) {
    final now = DateTime.now();
    final start = range.start;
    final end = range.end;
    if (start == null || end == null) {
      return false;
    }
    return start.year == now.year &&
        start.month == now.month &&
        start.day == now.day &&
        end.year == now.year &&
        end.month == now.month &&
        end.day == now.day;
  }
}

class _TripCard extends StatelessWidget {
  const _TripCard({required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final dateLabel = _tripDateLabel(trip.timestamps.createdAt, l10n);
    final statusLabel = _tripStatusLabel(l10n, trip.state);
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppSpacing.s16),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSpacing.s16),
        onTap: () {
          developer.log(
            'A abrir detalhe da viagem ${trip.id}.',
            name: 'DriverTripsScreen',
          );
          Navigator.of(context).pushNamed('/driver/trips/${trip.id}');
        },
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.s16),
          decoration: BoxDecoration(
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
                      dateLabel,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  _StatusPill(label: statusLabel),
                ],
              ),
              const SizedBox(height: AppSpacing.s12),
              Text(
                '${trip.pickup.address} → ${trip.destination.address}',
                style: AppTypography.body,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _tripDateLabel(DateTime? date, AppLocalizations l10n) {
    if (date == null) {
      return l10n.driverTripsDateUnavailable;
    }
    final format = DateFormat.yMMMMd('pt_PT').add_Hm();
    return format.format(date);
  }

  String _tripStatusLabel(AppLocalizations l10n, TripState state) {
    switch (state) {
      case TripState.requested:
        return l10n.driverTripsStatusRequested;
      case TripState.driverAssignedWaitingAcceptance:
        return l10n.driverTripsStatusAssigned;
      case TripState.driverAccepted:
        return l10n.driverTripsStatusAccepted;
      case TripState.driverDeclined:
        return l10n.driverTripsStatusDeclined;
      case TripState.noDriversAvailable:
        return l10n.clientDashboardCurrentTripStatusNoDriversAvailable;
      case TripState.driverEnRoute:
        return l10n.driverTripsStatusEnRoute;
      case TripState.driverArrived:
        return l10n.driverTripsStatusArrived;
      case TripState.inTrip:
        return l10n.driverTripsStatusInTrip;
      case TripState.arrivedDestination:
        return l10n.driverTripsStatusArrivedDestination;
      case TripState.extensionWindow:
        return l10n.driverTripsStatusExtensionWindow;
      case TripState.cancelledByClient:
        return l10n.driverTripsStatusCancelledByClient;
      case TripState.cancelledByDriver:
        return l10n.driverTripsStatusCancelledByDriver;
      case TripState.noShow:
        return l10n.driverTripsStatusNoShow;
      case TripState.completed:
        return l10n.driverTripsStatusCompleted;
      case TripState.chargeApplied:
        return l10n.driverTripsStatusChargeApplied;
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
        horizontal: AppSpacing.s12,
        vertical: AppSpacing.s4,
      ),
      decoration: BoxDecoration(
        color: AppColors.brand.withAlpha(26),
        borderRadius: BorderRadius.circular(AppSpacing.s16),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: AppColors.brand,
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.title,
    required this.description,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String description;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.s16),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        children: <Widget>[
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.s8),
          Text(
            description,
            style: AppTypography.body,
            textAlign: TextAlign.center,
          ),
          if (actionLabel != null && onAction != null) ...<Widget>[
            const SizedBox(height: AppSpacing.s12),
            OutlinedButton(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({
    required this.message,
    required this.onRetry,
  });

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
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.s16),
            ElevatedButton(
              onPressed: onRetry,
              child: Text(AppLocalizations.of(context).driverTripsRetry),
            ),
          ],
        ),
      ),
    );
  }
}
