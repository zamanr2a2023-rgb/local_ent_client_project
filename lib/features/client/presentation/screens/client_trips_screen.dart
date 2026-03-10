import 'dart:developer' as developer;
import '../../../../app/presentation/navigation/app_routes.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../app/ui/components/contextual_state_view.dart';
import '../../../../app/ui/components/list_filters/filter_bar.dart';
import '../../../../app/ui/components/list_filters/filter_results_empty_state.dart';
import '../../../../app/ui/components/list_filters/filters_bottom_sheet.dart';
import '../../../../core/domain/entities/sort_order.dart';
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
    final l10n = AppLocalizations.of(context);
    final controller = ref.read(clientTripsOverviewProvider.notifier);
    if (state.isLoading) {
      return ContextualStateView(
        title: l10n.clientTripsLoadingTitle,
        message: l10n.clientTripsLoadingMessage,
        showLoader: true,
        primaryActionLabel: l10n.retryAction,
        onPrimaryAction: controller.load,
      );
    }
    if (state.failure != null) {
      return _ErrorState(
        message: _failureMessage(l10n, state.failure!),
        onRetry: controller.load,
      );
    }
    final isEmpty = state.sections.isEmpty;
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
          if (isEmpty)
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
                          currentRange: state.dateRange,
                          hasActiveFilters: state.hasActiveFilters,
                        ),
                      )
                    : _EmptyState(
                        title: l10n.clientTripsEmptyTitle,
                        description: l10n.clientTripsEmptyBody,
                        actionLabel: l10n.clientTripsEmptyAction,
                        onAction: () => Navigator.of(
                          context,
                        ).pushNamed('/client/dashboard'),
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
                loadingMessage: l10n.clientTripsLoadingMoreMessage,
                isLoadingMore: state.isLoadingMore,
                hasMore: state.hasMore,
                onLoadMore: controller.loadMore,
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

  String _failureMessage(
    AppLocalizations l10n,
    ClientTripsOverviewFailure failure,
  ) {
    switch (failure) {
      case ClientTripsOverviewFailure.missingClient:
        return l10n.clientTripsMissingClientError;
      case ClientTripsOverviewFailure.loadFailed:
        return l10n.clientTripsLoadError;
    }
  }
}

class _PaginationFooter extends StatelessWidget {
  const _PaginationFooter({
    required this.loadingMessage,
    required this.isLoadingMore,
    required this.hasMore,
    required this.onLoadMore,
  });

  final String loadingMessage;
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
          children: [
            SizedBox(
              width: AppSpacing.s24,
              height: AppSpacing.s24,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(height: AppSpacing.s8),
            Text(loadingMessage, textAlign: TextAlign.center),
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

  final ClientTripsOverviewState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final controller = ref.read(clientTripsOverviewProvider.notifier);
    return FilterBar<SortOrder>(
      searchValue: state.searchQuery,
      searchHint: l10n.listFiltersSearchClientTripsHint,
      onSearchChanged: (value) {
        controller.updateSearchQuery(value);
      },
      quickChips: <FilterBarChipOption<Object>>[
        FilterBarChipOption<Object>(
          value: 'all',
          label: l10n.clientTripsFilterAll,
          isSelected: state.statusFilter == null,
        ),
        FilterBarChipOption<Object>(
          value: 'upcoming',
          label: l10n.clientTripsFilterUpcoming,
          isSelected: state.statusFilter == ClientTripStatus.upcoming,
        ),
        FilterBarChipOption<Object>(
          value: 'current',
          label: l10n.clientTripsFilterCurrent,
          isSelected: state.statusFilter == ClientTripStatus.current,
        ),
        FilterBarChipOption<Object>(
          value: 'completed',
          label: l10n.clientTripsFilterCompleted,
          isSelected: state.statusFilter == ClientTripStatus.completed,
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
          case 'upcoming':
            controller.updateStatus(ClientTripStatus.upcoming);
          case 'current':
            controller.updateStatus(ClientTripStatus.current);
          case 'completed':
            controller.updateStatus(ClientTripStatus.completed);
          default:
            controller.updateStatus(null);
        }
      },
      onSortSelected: controller.updateSortOrder,
      onMoreFiltersPressed: () => openMoreFilters(
        context,
        controller: controller,
        currentRange: state.dateRange,
        hasActiveFilters: state.hasActiveFilters,
      ),
    );
  }

  static Future<TripDateRange?> _pickDateRange(
    BuildContext context,
    ClientTripsOverviewController controller,
    TripDateRange? initialRange,
  ) async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 5),
      initialDateRange: initialRange?.start != null && initialRange?.end != null
          ? DateTimeRange(start: initialRange!.start!, end: initialRange.end!)
          : null,
      locale: Localizations.localeOf(context),
    );
    if (picked != null) {
      developer.log(
        'Intervalo de datas selecionado: ${picked.start} - ${picked.end}.',
        name: 'ClientTripsScreen',
      );
      final range = TripDateRange(start: picked.start, end: picked.end);
      await controller.updateDateRange(range);
      return range;
    }
    return null;
  }

  static Future<void> openMoreFilters(
    BuildContext context, {
    required ClientTripsOverviewController controller,
    required TripDateRange? currentRange,
    required bool hasActiveFilters,
  }) async {
    var selectedRange = currentRange;
    await FiltersBottomSheet.show(
      context: context,
      title: AppLocalizations.of(context).listFiltersMoreAction,
      child: StatefulBuilder(
        builder: (context, setState) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              OutlinedButton.icon(
                onPressed: () async {
                  final pickedRange = await _pickDateRange(
                    context,
                    controller,
                    selectedRange,
                  );
                  if (pickedRange != null) {
                    setState(() {
                      selectedRange = pickedRange;
                    });
                  }
                },
                icon: const Icon(Icons.date_range),
                label: Text(
                  _dateRangeLabel(
                    AppLocalizations.of(context),
                    selectedRange,
                  ),
                ),
              ),
              if (!hasActiveFilters)
                Padding(
                  padding: EdgeInsets.only(top: AppSpacing.s8),
                  child: Text(
                    AppLocalizations.of(context).listFiltersNoAdvancedFilters,
                    style: AppTypography.bodySmall,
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

  static String _dateRangeLabel(AppLocalizations l10n, TripDateRange? range) {
    if (range?.start == null || range?.end == null) {
      return l10n.listFiltersDateRange;
    }
    final format = DateFormat.yMMMMd(l10n.localeName);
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
    final dateFormat = DateFormat.yMMMMd(l10n.localeName);
    final timeFormat = DateFormat.Hm(l10n.localeName);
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
              child: Text(AppLocalizations.of(context).retryAction),
            ),
          ],
        ),
      ),
    );
  }
}
