import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../app/presentation/widgets/settings_action_button.dart';
import '../../../../app/ui/components/contextual_state_view.dart';
import '../../../../app/ui/components/list_filters/filter_bar.dart';
import '../../../../app/ui/components/list_filters/filter_results_empty_state.dart';
import '../../../../app/ui/components/list_filters/filters_bottom_sheet.dart';
import '../../../../core/domain/entities/sort_order.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../app/presentation/navigation/app_routes.dart';
import '../../../trips/domain/entities/driver_trip_filter.dart';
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
        actions: [SettingsActionButton(tooltip: l10n.settingsAction)],
      ),
      body: _buildBody(context, ref, state),
    );
  }

  Widget _buildBody(
    BuildContext context,
    WidgetRef ref,
    DriverTripsOverviewState state,
  ) {
    final l10n = AppLocalizations.of(context);
    final controller = ref.read(driverTripsOverviewProvider.notifier);
    if (state.isLoading) {
      return ContextualStateView(
        title: l10n.driverTripsLoadingDialog,
        message: l10n.driverTripsLoadingMessage,
        showLoader: true,
        primaryActionLabel: l10n.driverTripsRetry,
        onPrimaryAction: controller.load,
      );
    }
    if (state.errorMessage != null) {
      return _ErrorState(
        message: state.errorMessage!,
        onRetry: controller.load,
      );
    }
    return RefreshIndicator(
      onRefresh: controller.load,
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
                child: state.hasActiveFilters
                    ? FilterResultsEmptyState(
                        onResetFilters: controller.resetFilters,
                        onAdjustFilters: () => _FiltersSection.openMoreFilters(
                          context,
                          controller: controller,
                          selectedDateRange: state.dateRange,
                        ),
                      )
                    : _EmptyState(
                        title: l10n.driverTripsEmptyTitle,
                        description: l10n.driverTripsEmptyBody,
                        actionLabel:
                            l10n.driverTripsViewAvailableRequestsAction,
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
                delegate: SliverChildBuilderDelegate((context, index) {
                  final trip = state.trips[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.s16),
                    child: _TripCard(trip: trip),
                  );
                }, childCount: state.trips.length),
              ),
            ),
          if (state.trips.isNotEmpty)
            SliverToBoxAdapter(
              child: _PaginationFooter(
                isLoadingMore: state.isLoadingMore,
                hasMore: state.hasMore,
                onLoadMore: controller.loadMore,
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
    final l10n = AppLocalizations.of(context);
    if (isLoadingMore) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.s24,
          0,
          AppSpacing.s24,
          AppSpacing.s24,
        ),
        child: Column(
          children: [
            const SizedBox(
              width: AppSpacing.s24,
              height: AppSpacing.s24,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(height: AppSpacing.s8),
            Text(
              l10n.driverTripsLoadingMore,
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
        child: Text(AppLocalizations.of(context).listFiltersLoadMoreAction),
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
    return FilterBar<SortOrder>(
      searchValue: state.searchQuery,
      searchHint: l10n.listFiltersSearchDriverTripsHint,
      onSearchChanged: (value) => controller.updateSearchQuery(value),
      quickChips: <FilterBarChipOption<Object>>[
        FilterBarChipOption<Object>(
          value: 'all',
          label: l10n.driverTripsFilterAll,
          isSelected: state.status == DriverTripStatusFilter.all,
        ),
        FilterBarChipOption<Object>(
          value: 'completed',
          label: l10n.driverTripsFilterCompleted,
          isSelected: state.status == DriverTripStatusFilter.completed,
        ),
        FilterBarChipOption<Object>(
          value: 'cancelled',
          label: l10n.driverTripsFilterCancelled,
          isSelected: state.status == DriverTripStatusFilter.cancelled,
        ),
      ],
      selectedSort: state.sortOrder,
      sortOptions: <FilterBarSortOption<SortOrder>>[
        FilterBarSortOption<SortOrder>(
          value: SortOrder.descending,
          label: l10n.listFiltersSortNewest,
        ),
        FilterBarSortOption<SortOrder>(
          value: SortOrder.ascending,
          label: l10n.listFiltersSortOldest,
        ),
      ],
      hasActiveFilters: state.hasActiveFilters,
      onResetFilters: controller.resetFilters,
      onChipSelected: (chip) {
        switch (chip) {
          case 'completed':
            controller.updateStatus(DriverTripStatusFilter.completed);
          case 'cancelled':
            controller.updateStatus(DriverTripStatusFilter.cancelled);
          default:
            controller.updateStatus(DriverTripStatusFilter.all);
        }
      },
      onSortSelected: controller.updateSortOrder,
      onMoreFiltersPressed: () => openMoreFilters(
        context,
        controller: controller,
        selectedDateRange: state.dateRange,
      ),
    );
  }

  static Future<TripDateRange?> _pickDateRange(
    BuildContext context,
    DriverTripsOverviewController controller,
    TripDateRange initialRange,
  ) async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 5),
      initialDateRange: DateTimeRange(
        start: initialRange.start!,
        end: initialRange.end!,
      ),
      locale: Localizations.localeOf(context),
    );
    if (picked != null) {
      developer.log(
        'Intervalo de datas selecionado: ${picked.start} - ${picked.end}.',
        name: 'DriverTripsScreen',
      );
      final range = TripDateRange(
        start: picked.start,
        end: DateTime(
          picked.end.year,
          picked.end.month,
          picked.end.day,
          23,
          59,
        ),
      );
      await controller.updateDateRange(range);
      return range;
    }
    return null;
  }

  static Future<void> openMoreFilters(
    BuildContext context, {
    required DriverTripsOverviewController controller,
    required TripDateRange selectedDateRange,
  }) async {
    var currentRange = selectedDateRange;
    await FiltersBottomSheet.show(
      context: context,
      title: AppLocalizations.of(context).listFiltersMoreAction,
      child: StatefulBuilder(
        builder: (context, setState) {
          final label = _dateRangeLabel(context, currentRange);
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              OutlinedButton.icon(
                onPressed: () async {
                  final pickedRange = await _pickDateRange(
                    context,
                    controller,
                    currentRange,
                  );
                  if (pickedRange != null) {
                    setState(() {
                      currentRange = pickedRange;
                    });
                  }
                },
                icon: const Icon(Icons.date_range),
                label: Text(label),
              ),
              const SizedBox(height: AppSpacing.s8),
              TextButton(
                onPressed: controller.resetToToday,
                child: Text(
                  AppLocalizations.of(context).driverTripsFilterResetToday,
                ),
              ),
            ],
          );
        },
      ),
      onClear: () {
        controller.resetFilters();
        Navigator.of(context).pop();
      },
      onApply: () {
        Navigator.of(context).pop();
      },
    );
  }

  static String _dateRangeLabel(BuildContext context, TripDateRange range) {
    final l10n = AppLocalizations.of(context);
    if (range.start == null || range.end == null) {
      return l10n.listFiltersDateRange;
    }
    final format = DateFormat.yMMMMd(
      Localizations.localeOf(context).toString(),
    );
    return '${format.format(range.start!)} - ${format.format(range.end!)}';
  }
}

class _TripCard extends StatelessWidget {
  const _TripCard({required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final dateLabel = _tripDateLabel(trip.timestamps.createdAt, l10n, locale);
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
          Navigator.of(context).pushNamed(AppRoutes.driverTripDetail(trip.id));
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

  String _tripDateLabel(
    DateTime? date,
    AppLocalizations l10n,
    String locale,
  ) {
    if (date == null) {
      return l10n.driverTripsDateUnavailable;
    }
    final format = DateFormat.yMMMMd(locale).add_Hm();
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
        style: Theme.of(
          context,
        ).textTheme.labelMedium?.copyWith(color: AppColors.brand),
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
