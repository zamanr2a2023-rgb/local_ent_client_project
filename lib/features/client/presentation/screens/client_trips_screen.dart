import 'dart:developer' as developer;
import '../../../../app/presentation/navigation/app_routes.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../app/ui/components/contextual_state_view.dart';
import '../../../../core/domain/value_objects/money.dart';
import '../../../../core/services/currency_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../trips/domain/entities/client_trip_overview.dart';
import '../../../trips/domain/entities/client_trip_status.dart';
import '../../../trips/domain/entities/trip_date_range.dart';
import '../../../trips/domain/entities/trip_state.dart';
import '../providers/client_trips_overview_provider.dart';

class ClientTripsScreen extends ConsumerWidget {
  const ClientTripsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(clientTripsOverviewProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.clientTripsTitle)),
      body: _buildBody(context, ref, state),
    );
  }

  Widget _buildBody(
    BuildContext context,
    WidgetRef ref,
    ClientTripsOverviewState state,
  ) {
    if (state.isLoading) {
      return ContextualStateView(
        title: 'A carregar histórico',
        message: 'A preparar as suas viagens mais recentes.',
        showLoader: true,
        primaryActionLabel: AppLocalizations.of(context).retryAction,
        onPrimaryAction: () =>
            ref.read(clientTripsOverviewProvider.notifier).load(),
      );
    }
    if (state.errorMessage != null) {
      return _ErrorState(
        message: state.errorMessage!,
        onRetry: () => ref.read(clientTripsOverviewProvider.notifier).load(),
      );
    }
    final isEmpty = state.sections.isEmpty;
    return RefreshIndicator(
      onRefresh: () => ref.read(clientTripsOverviewProvider.notifier).load(),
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
          if (isEmpty)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.s24,
                0,
                AppSpacing.s24,
                AppSpacing.s24,
              ),
              sliver: SliverToBoxAdapter(
                child: _EmptyState(
                  title: AppLocalizations.of(context).clientTripsEmptyTitle,
                  description: AppLocalizations.of(
                    context,
                  ).clientTripsEmptyBody,
                  actionLabel: 'Pedir viagem',
                  onAction: () =>
                      Navigator.of(context).pushNamed('/client/dashboard'),
                ),
              ),
            )
          else
            ...state.sections.expand(
              (section) => _buildSectionSlivers(context, section),
            ),
          if (state.sections.isNotEmpty)
            SliverToBoxAdapter(
              child: _PaginationFooter(
                isLoadingMore: state.isLoadingMore,
                hasMore: state.hasMore,
                onLoadMore: () =>
                    ref.read(clientTripsOverviewProvider.notifier).loadMore(),
              ),
            ),
        ],
      ),
    );
  }

  List<Widget> _buildSectionSlivers(
    BuildContext context,
    ClientTripSection section,
  ) {
    final l10n = AppLocalizations.of(context);
    return <Widget>[
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s24),
        sliver: SliverToBoxAdapter(
          child: Text(
            _sectionTitle(l10n, section.status),
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
      ),
      const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.s12)),
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s24),
        sliver: SliverList(
          delegate: SliverChildBuilderDelegate((context, index) {
            final item = section.trips[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.s16),
              child: _TripCard(item: item),
            );
          }, childCount: section.trips.length),
        ),
      ),
      const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.s24)),
    ];
  }

  String _sectionTitle(AppLocalizations l10n, ClientTripStatus status) {
    switch (status) {
      case ClientTripStatus.upcoming:
        return l10n.clientTripsSectionUpcoming;
      case ClientTripStatus.current:
        return l10n.clientTripsSectionCurrent;
      case ClientTripStatus.completed:
        return l10n.clientTripsSectionCompleted;
    }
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

  final ClientTripsOverviewState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final controller = ref.read(clientTripsOverviewProvider.notifier);
    final dateRangeLabel = _dateRangeLabel(l10n, state.dateRange);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          l10n.clientTripsFiltersTitle,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: AppSpacing.s12),
        Wrap(
          spacing: AppSpacing.s8,
          runSpacing: AppSpacing.s8,
          children: <Widget>[
            ChoiceChip(
              label: Text(l10n.clientTripsFilterAll),
              selected: state.statusFilter == null,
              onSelected: (_) => controller.updateStatus(null),
            ),
            ChoiceChip(
              label: Text(l10n.clientTripsFilterUpcoming),
              selected: state.statusFilter == ClientTripStatus.upcoming,
              onSelected: (_) =>
                  controller.updateStatus(ClientTripStatus.upcoming),
            ),
            ChoiceChip(
              label: Text(l10n.clientTripsFilterCurrent),
              selected: state.statusFilter == ClientTripStatus.current,
              onSelected: (_) =>
                  controller.updateStatus(ClientTripStatus.current),
            ),
            ChoiceChip(
              label: Text(l10n.clientTripsFilterCompleted),
              selected: state.statusFilter == ClientTripStatus.completed,
              onSelected: (_) =>
                  controller.updateStatus(ClientTripStatus.completed),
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
            if (state.dateRange != null) ...<Widget>[
              const SizedBox(width: AppSpacing.s8),
              TextButton(
                onPressed: controller.clearDateRange,
                child: Text(l10n.clientTripsFilterClearDates),
              ),
            ],
          ],
        ),
      ],
    );
  }

  Future<void> _pickDateRange(
    BuildContext context,
    ClientTripsOverviewController controller,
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
        name: 'ClientTripsScreen',
      );
      await controller.updateDateRange(
        TripDateRange(start: picked.start, end: picked.end),
      );
    }
  }

  String _dateRangeLabel(AppLocalizations l10n, TripDateRange? range) {
    if (range?.start == null || range?.end == null) {
      return l10n.clientTripsFilterDateRange;
    }
    final format = DateFormat.yMMMMd('pt_PT');
    return '${format.format(range!.start!)} - ${format.format(range.end!)}';
  }
}

class _TripCard extends StatelessWidget {
  const _TripCard({required this.item});

  final ClientTripListItem item;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final trip = item.trip;
    final dateLabel = _tripDateLabel(item.date, l10n);
    final statusLabel = _tripStatusLabel(l10n, trip.state);
    final locale = Localizations.localeOf(context).toString();
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppSpacing.s16),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSpacing.s16),
        onTap: () {
          developer.log(
            'A abrir detalhe da viagem ${trip.id}.',
            name: 'ClientTripsScreen',
          );
          Navigator.of(context).pushNamed(AppRoutes.clientTripDetail(trip.id));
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
              if (item.finalCostMinor != null) ...<Widget>[
                const SizedBox(height: AppSpacing.s12),
                Text(
                  '${l10n.clientTripsFinalCostLabel}: '
                  '${euroCurrencyFormatter.formatMinor(
                    item.finalCostMinor!,
                    locale: locale,
                    sourceCurrency: CurrencyCode.eur,
                  )}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ],
          ),
        ),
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
      case TripState.driverAssignedWaitingAcceptance:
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
      case TripState.cancelledByClient:
        return l10n.clientDashboardCurrentTripStatusCancelledByClient;
      case TripState.cancelledByDriver:
        return l10n.clientDashboardCurrentTripStatusCancelledByDriver;
      case TripState.noShow:
        return l10n.clientDashboardCurrentTripStatusNoShow;
      case TripState.completed:
        return l10n.clientDashboardCurrentTripStatusCompleted;
      case TripState.chargeApplied:
        return l10n.clientDashboardCurrentTripStatusChargeApplied;
      case TripState.noDriversAvailable:
        return l10n.clientDashboardCurrentTripStatusNoDriversAvailable;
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
        borderRadius: BorderRadius.circular(AppSpacing.s12),
      ),
      child: Text(
        label,
        style: Theme.of(
          context,
        ).textTheme.bodySmall?.copyWith(color: AppColors.brand),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(title, style: AppTypography.title),
          const SizedBox(height: AppSpacing.s8),
          Text(description, style: AppTypography.body),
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
