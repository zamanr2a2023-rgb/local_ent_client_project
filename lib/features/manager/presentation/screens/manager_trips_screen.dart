import 'dart:developer' as developer;
import '../../../../app/presentation/navigation/app_routes.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../app/presentation/widgets/settings_action_button.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../app/ui/components/list_filters/filter_bar.dart';
import '../../../../app/ui/components/list_filters/filter_results_empty_state.dart';
import '../../../../app/ui/components/list_filters/filters_bottom_sheet.dart';
import '../../../../core/domain/entities/sort_order.dart';
import '../../../../core/presentation/formatters/display_identity_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../trips/domain/entities/operational_trip_filter.dart';
import '../../../trips/domain/entities/trip.dart';
import '../../../trips/domain/entities/trip_date_range.dart';
import '../../../trips/domain/entities/trip_state.dart';
import '../mappers/manager_support_status_presenter.dart';
import '../mappers/manager_trip_status_presenter.dart';
import '../mappers/manager_unfulfilled_reason_presenter.dart';
import '../providers/manager_operational_trips_provider.dart';

class ManagerTripsScreen extends ConsumerWidget {
  const ManagerTripsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final tripsState = ref.watch(managerOperationalTripsProvider);
    final controller = ref.read(managerOperationalTripsProvider.notifier);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l10n.managerTripsTitle),
        actions: [SettingsActionButton(tooltip: l10n.settingsAction)],
      ),
      body: SafeArea(
        child: _buildBody(
          context: context,
          state: tripsState,
          controller: controller,
          onRefresh: controller.load,
          onLoadMore: controller.loadMore,
        ),
      ),
    );
  }

  Widget _buildBody({
    required BuildContext context,
    required ManagerOperationalTripsState state,
    required ManagerOperationalTripsController controller,
    required Future<void> Function() onRefresh,
    required Future<void> Function() onLoadMore,
  }) {
    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.failure != null) {
      return _ErrorTripsState(
        failure: state.failure!,
        onRetry: () => onRefresh(),
      );
    }
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.s24),
        children: <Widget>[
          _ManagerFiltersSection(
            state: state,
            controller: controller,
          ),
          const SizedBox(height: AppSpacing.s24),
          if (state.trips.isEmpty)
            _EmptyTripsState(
              hasActiveFilters: state.hasActiveFilters,
              onResetFilters: controller.resetFilters,
              onAdjustFilters: () => _ManagerFiltersSection.openMoreFilters(
                context,
                state: state,
                controller: controller,
              ),
            )
          else ...<Widget>[
            for (final trip in state.trips) ...<Widget>[
              _TripCard(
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
              ),
              const SizedBox(height: AppSpacing.s12),
            ],
            _PaginationFooter(
              isLoadingMore: state.isLoadingMore,
              hasMore: state.hasMore,
              onLoadMore: onLoadMore,
            ),
          ],
        ],
      ),
    );
  }
}

class _ManagerFiltersSection extends StatelessWidget {
  const _ManagerFiltersSection({
    required this.state,
    required this.controller,
  });

  final ManagerOperationalTripsState state;
  final ManagerOperationalTripsController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return FilterBar<SortOrder>(
      searchValue: state.searchQuery,
      searchHint: l10n.listFiltersSearchManagerTripsHint,
      onSearchChanged: controller.updateSearchQuery,
      quickChips: <FilterBarChipOption<Object>>[
        FilterBarChipOption<Object>(
          value: 'all',
          label: l10n.listFiltersScopeAll,
          isSelected: state.status == OperationalTripStatusFilter.all,
        ),
        FilterBarChipOption<Object>(
          value: 'open',
          label: l10n.managerTripsFilterOpen,
          isSelected: state.status == OperationalTripStatusFilter.open,
        ),
        FilterBarChipOption<Object>(
          value: 'finalized',
          label: l10n.managerTripsFilterFinalized,
          isSelected: state.status == OperationalTripStatusFilter.finalized,
        ),
        FilterBarChipOption<Object>(
          value: 'cancelled',
          label: l10n.managerTripsFilterCancelled,
          isSelected: state.status == OperationalTripStatusFilter.cancelled,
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
          case 'open':
            controller.updateStatus(OperationalTripStatusFilter.open);
          case 'finalized':
            controller.updateStatus(OperationalTripStatusFilter.finalized);
          case 'cancelled':
            controller.updateStatus(OperationalTripStatusFilter.cancelled);
          default:
            controller.updateStatus(OperationalTripStatusFilter.all);
        }
      },
      onSortSelected: controller.updateSortOrder,
      onMoreFiltersPressed: () => openMoreFilters(
        context,
        state: state,
        controller: controller,
      ),
    );
  }

  static Future<void> openMoreFilters(
    BuildContext context, {
    required ManagerOperationalTripsState state,
    required ManagerOperationalTripsController controller,
  }) async {
    var selectedRange = state.dateRange;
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
                  final now = DateTime.now();
                  final picked = await showDateRangePicker(
                    context: context,
                    firstDate: DateTime(now.year - 5),
                    lastDate: DateTime(now.year + 5),
                    initialDateRange:
                        selectedRange?.start != null &&
                            selectedRange?.end != null
                        ? DateTimeRange(
                            start: selectedRange!.start!,
                            end: selectedRange!.end!,
                          )
                        : null,
                    locale: Localizations.localeOf(context),
                  );
                  if (picked != null) {
                    final range = TripDateRange(
                      start: picked.start,
                      end: DateTime(
                        picked.end.year,
                        picked.end.month,
                        picked.end.day,
                        23,
                        59,
                        59,
                      ),
                    );
                    await controller.updateDateRange(
                      range,
                    );
                    setState(() {
                      selectedRange = range;
                    });
                  }
                },
                icon: const Icon(Icons.date_range),
                label: Text(_dateRangeLabel(context, selectedRange)),
              ),
              const SizedBox(height: AppSpacing.s8),
              TextButton(
                onPressed: () {
                  controller.clearDateRange();
                  Navigator.of(context).pop();
                },
                child: Text(
                  AppLocalizations.of(context).listFiltersClearDateRangeAction,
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

  static String _dateRangeLabel(BuildContext context, TripDateRange? range) {
    if (range?.start == null || range?.end == null) {
      return AppLocalizations.of(context).listFiltersDateRange;
    }
    final format = DateFormat.yMMMMd(
      Localizations.localeOf(context).toString(),
    );
    return '${format.format(range!.start!)} - ${format.format(range.end!)}';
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
        child: Text(AppLocalizations.of(context).listFiltersLoadMoreAction),
      ),
    );
  }
}

class _TripCard extends StatelessWidget {
  const _TripCard({required this.trip, required this.onTap});

  static const ManagerUnfulfilledReasonPresenter _reasonPresenter =
      ManagerUnfulfilledReasonPresenter();
  static const ManagerTripStatusPresenter _statusPresenter =
      ManagerTripStatusPresenter();
  static const ManagerSupportStatusPresenter _supportStatusPresenter =
      ManagerSupportStatusPresenter();
  static const DisplayIdentityFormatter _identityFormatter =
      DisplayIdentityFormatter();

  final Trip trip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final clientSupport = trip.clientSupport;
    final clientIdentity = _identityFormatter.person(
      displayName: clientSupport?.displayName,
      fullName: trip.participants.clientSummary?.displayName,
      phone: clientSupport?.phone,
      id: trip.participants.clientId,
      referenceLabel: l10n.identityReferenceLabel,
      logContext: 'ManagerTripsScreen',
    );
    final driverIdentity = _identityFormatter.person(
      displayName: trip.participants.driverSummary?.displayName,
      id: trip.participants.driverId,
      referenceLabel: l10n.identityReferenceLabel,
      logContext: 'ManagerTripsScreen',
    );
    final vehicleIdentity = _identityFormatter.vehicle(
      plate: trip.participants.vehicleSummary?.plate,
      id: trip.participants.vehicleId,
      referenceLabel: l10n.identityReferenceLabel,
      logContext: 'ManagerTripsScreen',
    );
    final unfulfilledReason = trip.state == TripState.noDriversAvailable
        ? _reasonPresenter.present(l10n, trip.unfulfilledReason)
        : null;
    final routeTitle = _identityFormatter.tripTitle(
      pickupAddress: trip.pickup.address,
      destinationAddress: trip.destination.address,
      fallbackTitle: l10n.managerTripTitleFallback,
    );
    final statusPresentation = _statusPresenter.present(
      l10n: l10n,
      state: trip.state,
    );
    final supportStatusLabel = _supportStatusPresenter.labelForCode(
      l10n,
      trip.supportStatus,
      legacyRawValue: trip.supportStatus,
    );
    final locale = Localizations.localeOf(context).toString();
    final statusEnteredAt = trip.statusEnteredAt == null
        ? null
        : DateFormat.yMMMd(locale).add_Hm().format(trip.statusEnteredAt!);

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
                      routeTitle,
                      style: AppTypography.title,
                    ),
                  ),
                  _StatusPill(presentation: statusPresentation),
                ],
              ),
              if (clientIdentity.title.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.s8),
                Text(
                  '${l10n.tripParticipantClientLabel}: ${clientIdentity.title}',
                  style: AppTypography.bodySmall,
                ),
                if (clientIdentity.hasSubtitle) ...[
                  const SizedBox(height: AppSpacing.s4),
                  Text(
                    clientIdentity.subtitle!,
                    style: AppTypography.caption,
                  ),
                ],
              ],
              if (trip.participants.driverId?.isNotEmpty ?? false) ...[
                const SizedBox(height: AppSpacing.s8),
                Text(
                  '${l10n.tripParticipantDriverLabel}: ${driverIdentity.title}',
                  style: AppTypography.bodySmall,
                ),
              ],
              if (trip.participants.vehicleId?.isNotEmpty ?? false) ...[
                const SizedBox(height: AppSpacing.s8),
                Text(
                  '${l10n.tripParticipantVehicleLabel}: ${vehicleIdentity.title}',
                  style: AppTypography.bodySmall,
                ),
              ],
              if ((trip.supportStatus ?? '').trim().isNotEmpty) ...[
                const SizedBox(height: AppSpacing.s8),
                Text(
                  '${l10n.managerTripSupportStatusLabel}: $supportStatusLabel',
                  style: AppTypography.bodySmall,
                ),
              ],
              if (statusEnteredAt != null) ...[
                const SizedBox(height: AppSpacing.s8),
                Text(
                  '${l10n.managerTripStatusUpdatedAtLabel}: $statusEnteredAt',
                  style: AppTypography.caption,
                ),
              ],
              if ((trip.supportNote ?? '').trim().isNotEmpty) ...[
                const SizedBox(height: AppSpacing.s4),
                Text(
                  '${l10n.managerTripNoteLabel}: ${trip.supportNote}',
                  style: AppTypography.bodySmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              if (unfulfilledReason != null) ...[
                const SizedBox(height: AppSpacing.s8),
                Text(
                  '${l10n.managerTripReasonLabel}: ${unfulfilledReason.label}',
                  style: AppTypography.bodySmall,
                ),
                if (unfulfilledReason.hasTechnicalCode) ...[
                  const SizedBox(height: AppSpacing.s4),
                  Text(
                    '${l10n.managerTripTechnicalCodeLabel}: '
                    '${unfulfilledReason.technicalCode}',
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
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.presentation});

  final ManagerTripStatusPresentation presentation;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s8,
        vertical: AppSpacing.s4,
      ),
      decoration: BoxDecoration(
        color: presentation.backgroundColor,
        borderRadius: BorderRadius.circular(AppSpacing.s8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(
            presentation.icon,
            size: 14,
            color: presentation.foregroundColor,
          ),
          const SizedBox(width: AppSpacing.s4),
          Text(
            presentation.label,
            style: AppTypography.bodySmall.copyWith(
              color: presentation.foregroundColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyTripsState extends StatelessWidget {
  const _EmptyTripsState({
    required this.hasActiveFilters,
    required this.onResetFilters,
    required this.onAdjustFilters,
  });

  final bool hasActiveFilters;
  final VoidCallback onResetFilters;
  final VoidCallback onAdjustFilters;

  @override
  Widget build(BuildContext context) {
    if (hasActiveFilters) {
      return FilterResultsEmptyState(
        onResetFilters: onResetFilters,
        onAdjustFilters: onAdjustFilters,
      );
    }
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s24),
        child: Text(
          AppLocalizations.of(context).managerTripsEmptyState,
          style: AppTypography.body,
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

class _ErrorTripsState extends StatelessWidget {
  const _ErrorTripsState({
    required this.failure,
    required this.onRetry,
  });

  final ManagerOperationalTripsFailure failure;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final message = switch (failure) {
      ManagerOperationalTripsFailure.loadFailed => l10n.managerTripsLoadError,
    };
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              style: AppTypography.body,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.s16),
            FilledButton(
              onPressed: onRetry,
              child: Text(l10n.retryAction),
            ),
          ],
        ),
      ),
    );
  }
}
