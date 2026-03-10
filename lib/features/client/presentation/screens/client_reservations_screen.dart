import 'dart:developer' as developer;
import '../../../../app/presentation/navigation/app_routes.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/ui/components/app_button.dart';
import '../../../../app/ui/components/list_filters/filter_bar.dart';
import '../../../../app/ui/components/list_filters/filter_results_empty_state.dart';
import '../../../../app/ui/components/list_filters/filters_bottom_sheet.dart';
import '../../../../core/domain/entities/sort_order.dart';
import '../../../../l10n/app_localizations.dart';
import '../mappers/reservation_copy_presenter.dart';
import '../../../trips/domain/entities/reservation.dart';
import '../../../trips/domain/entities/client_reservation_filter.dart';
import '../../../trips/domain/entities/reservation_overview.dart';
import '../../../trips/domain/entities/reservation_status.dart';
import '../../../trips/domain/entities/trip_date_range.dart';
import '../providers/reservation_action_provider.dart';
import '../providers/reservation_overview_provider.dart';

class ClientReservationsScreen extends ConsumerWidget {
  const ClientReservationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(reservationOverviewProvider);
    final actionState = ref.watch(reservationActionProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.clientReservationsTitle),
        actions: <Widget>[
          IconButton(
            tooltip: l10n.clientReservationsCreateAction,
            icon: const Icon(Icons.add),
            onPressed: () {
              developer.log(
                'A iniciar criação de reserva.',
                name: 'ClientReservationsScreen',
              );
              Navigator.of(context).pushNamed(AppRoutes.clientReservationsNew);
            },
          ),
        ],
      ),
      body: _buildBody(context, ref, state, actionState),
    );
  }

  Widget _buildBody(
    BuildContext context,
    WidgetRef ref,
    ReservationOverviewState state,
    ReservationActionState actionState,
  ) {
    final l10n = AppLocalizations.of(context);
    final controller = ref.read(reservationOverviewProvider.notifier);
    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.failure != null) {
      return _ErrorState(
        message: _failureMessage(l10n, state.failure!),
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
              child: _FiltersSection(state: state),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.s24)),
          if (state.upcoming.isEmpty && state.past.isEmpty)
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s24),
              sliver: SliverToBoxAdapter(
                child: state.hasActiveFilters
                    ? FilterResultsEmptyState(
                        onResetFilters: controller.resetFilters,
                        onAdjustFilters: () => _FiltersSection.openMoreFilters(
                          context,
                          state: state,
                          controller: controller,
                        ),
                      )
                    : _EmptyState(
                        onCreate: () {
                          Navigator.of(
                            context,
                          ).pushNamed(AppRoutes.clientReservationsNew);
                        },
                      ),
              ),
            ),
          if (state.upcoming.isNotEmpty)
            ..._buildReservationSectionSlivers(
              context: context,
              title: l10n.listFiltersScopeUpcoming,
              reservations: state.upcoming,
              onEdit: (reservation) => _handleEdit(context, reservation),
              onCancel: actionState.isSubmitting
                  ? null
                  : (reservation) => _handleCancel(context, ref, reservation),
              includeTopPadding: true,
            ),
          if (state.past.isNotEmpty) ...<Widget>[
            if (state.upcoming.isNotEmpty)
              const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.s24)),
            ..._buildReservationSectionSlivers(
              context: context,
              title: l10n.listFiltersScopePast,
              reservations: state.past,
              onEdit: null,
              onCancel: null,
              includeTopPadding: false,
            ),
          ],
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.s24)),
        ],
      ),
    );
  }

  String _failureMessage(
    AppLocalizations l10n,
    ReservationOverviewFailure failure,
  ) {
    switch (failure) {
      case ReservationOverviewFailure.missingClient:
        return l10n.clientReservationsMissingClientError;
      case ReservationOverviewFailure.accessDenied:
        return l10n.clientReservationsAccessDeniedError;
      case ReservationOverviewFailure.loadFailed:
        return l10n.clientReservationsLoadError;
    }
  }

  List<Widget> _buildReservationSectionSlivers({
    required BuildContext context,
    required String title,
    required List<ReservationOverview> reservations,
    required ValueChanged<Reservation>? onEdit,
    required ValueChanged<Reservation>? onCancel,
    required bool includeTopPadding,
  }) {
    return <Widget>[
      SliverPadding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.s24,
          includeTopPadding ? AppSpacing.s24 : 0,
          AppSpacing.s24,
          0,
        ),
        sliver: SliverToBoxAdapter(
          child: Text(title, style: Theme.of(context).textTheme.titleMedium),
        ),
      ),
      const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.s12)),
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s24),
        sliver: SliverList(
          delegate: SliverChildBuilderDelegate((context, index) {
            final overview = reservations[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.s16),
              child: _ReservationCard(
                overview: overview,
                onEdit: overview.canEdit ? onEdit : null,
                onCancel: overview.canCancel ? onCancel : null,
              ),
            );
          }, childCount: reservations.length),
        ),
      ),
    ];
  }

  void _handleEdit(BuildContext context, Reservation reservation) {
    developer.log(
      'A editar reserva ${reservation.id}.',
      name: 'ClientReservationsScreen',
    );
    Navigator.of(
      context,
    ).pushNamed(AppRoutes.clientReservationsEdit, arguments: reservation);
  }

  Future<void> _handleCancel(
    BuildContext context,
    WidgetRef ref,
    Reservation reservation,
  ) async {
    final l10n = AppLocalizations.of(context);
    final isRecurringSeries = reservation.recurrence != null;
    final shouldCancel = await showDialog<bool>(
      context: context,
      builder: (context) {
        final l10n = AppLocalizations.of(context);
        return AlertDialog(
          title: Text(
            isRecurringSeries
                ? l10n.clientReservationsCancelSeriesTitle
                : l10n.clientReservationsCancelSingleTitle,
          ),
          content: Text(
            isRecurringSeries
                ? l10n.clientReservationsCancelSeriesDescription
                : l10n.clientReservationsCancelSingleDescription,
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.clientReservationsKeepAction),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(
                isRecurringSeries
                    ? l10n.clientReservationsCancelSeriesAction
                    : l10n.clientReservationsCancelReservationAction,
              ),
            ),
          ],
        );
      },
    );
    if (shouldCancel != true) {
      return;
    }
    developer.log(
      'A cancelar reserva ${reservation.id}.',
      name: 'ClientReservationsScreen',
    );
    final updated = await ref
        .read(reservationActionProvider.notifier)
        .cancel(reservation);
    if (updated != null && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(
        SnackBar(
          content: Text(
            isRecurringSeries
                ? l10n.clientReservationsSeriesCancelled
                : l10n.clientReservationsCancelled,
          ),
        ),
      );
      await ref.read(reservationOverviewProvider.notifier).load();
    }
  }
}

class _FiltersSection extends ConsumerWidget {
  const _FiltersSection({required this.state});

  final ReservationOverviewState state;
  static const ReservationCopyPresenter _copyPresenter =
      ReservationCopyPresenter();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final controller = ref.read(reservationOverviewProvider.notifier);
    return FilterBar<SortOrder>(
      searchValue: state.searchQuery,
      searchHint: l10n.listFiltersSearchReservationsHint,
      onSearchChanged: controller.updateSearchQuery,
      quickChips: <FilterBarChipOption<Object>>[
        FilterBarChipOption<Object>(
          value: 'all',
          label: l10n.listFiltersScopeAll,
          isSelected: state.scope == ClientReservationScopeFilter.all,
        ),
        FilterBarChipOption<Object>(
          value: 'upcoming',
          label: l10n.listFiltersScopeUpcoming,
          isSelected: state.scope == ClientReservationScopeFilter.upcoming,
        ),
        FilterBarChipOption<Object>(
          value: 'past',
          label: l10n.listFiltersScopePast,
          isSelected: state.scope == ClientReservationScopeFilter.past,
        ),
      ],
      selectedSort: state.sortOrder,
      sortOptions: <FilterBarSortOption<SortOrder>>[
        FilterBarSortOption<SortOrder>(
          value: SortOrder.ascending,
          label: l10n.listFiltersSortNearest,
        ),
        FilterBarSortOption<SortOrder>(
          value: SortOrder.descending,
          label: l10n.listFiltersSortNewest,
        ),
      ],
      hasActiveFilters: state.hasActiveFilters,
      onResetFilters: controller.resetFilters,
      onChipSelected: (chip) {
        switch (chip) {
          case 'upcoming':
            controller.updateScope(ClientReservationScopeFilter.upcoming);
          case 'past':
            controller.updateScope(ClientReservationScopeFilter.past);
          default:
            controller.updateScope(ClientReservationScopeFilter.all);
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
    required ReservationOverviewState state,
    required ReservationOverviewController controller,
  }) async {
    var status = state.status;
    var weekday = state.weekday;
    var range = state.dateRange;
    await FiltersBottomSheet.show(
      context: context,
      title: AppLocalizations.of(context).listFiltersMoreAction,
      child: StatefulBuilder(
        builder: (context, setState) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              DropdownButtonFormField<ReservationStatus?>(
                initialValue: status,
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(
                    context,
                  ).listFiltersStatusLabel,
                  border: OutlineInputBorder(),
                ),
                items: <DropdownMenuItem<ReservationStatus?>>[
                  DropdownMenuItem<ReservationStatus?>(
                    value: null,
                    child: Text(
                      AppLocalizations.of(context).listFiltersScopeAll,
                    ),
                  ),
                  DropdownMenuItem<ReservationStatus?>(
                    value: ReservationStatus.scheduled,
                    child: Text(
                      _copyPresenter.statusLabel(
                        AppLocalizations.of(context),
                        ReservationStatus.scheduled,
                      ),
                    ),
                  ),
                  DropdownMenuItem<ReservationStatus?>(
                    value: ReservationStatus.pending,
                    child: Text(
                      _copyPresenter.statusLabel(
                        AppLocalizations.of(context),
                        ReservationStatus.pending,
                      ),
                    ),
                  ),
                  DropdownMenuItem<ReservationStatus?>(
                    value: ReservationStatus.confirmed,
                    child: Text(
                      _copyPresenter.statusLabel(
                        AppLocalizations.of(context),
                        ReservationStatus.confirmed,
                      ),
                    ),
                  ),
                  DropdownMenuItem<ReservationStatus?>(
                    value: ReservationStatus.cancelled,
                    child: Text(
                      _copyPresenter.statusLabel(
                        AppLocalizations.of(context),
                        ReservationStatus.cancelled,
                      ),
                    ),
                  ),
                  DropdownMenuItem<ReservationStatus?>(
                    value: ReservationStatus.completed,
                    child: Text(
                      _copyPresenter.statusLabel(
                        AppLocalizations.of(context),
                        ReservationStatus.completed,
                      ),
                    ),
                  ),
                ],
                onChanged: (value) {
                  setState(() {
                    status = value;
                  });
                },
              ),
              const SizedBox(height: AppSpacing.s12),
              DropdownButtonFormField<int?>(
                initialValue: weekday,
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(
                    context,
                  ).listFiltersWeekdayLabel,
                  border: OutlineInputBorder(),
                ),
                items: <DropdownMenuItem<int?>>[
                  DropdownMenuItem<int?>(
                    value: null,
                    child: Text(
                      AppLocalizations.of(context).listFiltersScopeAll,
                    ),
                  ),
                  ...List<DropdownMenuItem<int?>>.generate(7, (index) {
                    final weekday = index + 1;
                    return DropdownMenuItem<int?>(
                      value: weekday,
                      child: Text(
                        _copyPresenter.weekdayLongLabel(
                          AppLocalizations.of(context),
                          weekday,
                        ),
                      ),
                    );
                  }),
                ],
                onChanged: (value) {
                  setState(() {
                    weekday = value;
                  });
                },
              ),
              const SizedBox(height: AppSpacing.s12),
              OutlinedButton.icon(
                onPressed: () async {
                  final now = DateTime.now();
                  final picked = await showDateRangePicker(
                    context: context,
                    firstDate: DateTime(now.year - 5),
                    lastDate: DateTime(now.year + 5),
                    initialDateRange: range?.start != null && range?.end != null
                        ? DateTimeRange(
                            start: range!.start!,
                            end: range!.end!,
                          )
                        : null,
                    locale: Localizations.localeOf(context),
                  );
                  if (picked != null) {
                    setState(() {
                      range = TripDateRange(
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
                    });
                  }
                },
                icon: const Icon(Icons.date_range),
                label: Text(_dateRangeLabel(context, range)),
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
        controller.applyAdvancedFilters(
          status: status,
          dateRange: range,
          weekday: weekday,
        );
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

class _ReservationCard extends StatelessWidget {
  const _ReservationCard({
    required this.overview,
    required this.onEdit,
    required this.onCancel,
  });

  final ReservationOverview overview;
  final ValueChanged<Reservation>? onEdit;
  final ValueChanged<Reservation>? onCancel;
  static const ReservationCopyPresenter _copyPresenter =
      ReservationCopyPresenter();

  @override
  Widget build(BuildContext context) {
    final reservation = overview.reservation;
    final locale = Localizations.localeOf(context).toString();
    final dateFormat = DateFormat.yMMMMd(locale);
    final timeFormat = DateFormat.Hm(locale);
    final statusLabel = _copyPresenter.statusLabel(
      AppLocalizations.of(context),
      reservation.status,
    );
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s16),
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
                  '${dateFormat.format(reservation.scheduledAt)} · '
                  '${timeFormat.format(reservation.scheduledAt)}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              _StatusPill(label: statusLabel),
            ],
          ),
          const SizedBox(height: AppSpacing.s12),
          _LocationRow(
            label: AppLocalizations.of(context).clientTripsPickupLabel,
            address: reservation.pickup.address,
          ),
          const SizedBox(height: AppSpacing.s8),
          _LocationRow(
            label: AppLocalizations.of(context).clientTripsDestinationLabel,
            address: reservation.destination.address,
          ),
          const SizedBox(height: AppSpacing.s12),
          Text(
            '${AppLocalizations.of(context).clientReservationsTransportLabel}: '
            '${reservation.transportType.name}',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          if (reservation.recurrence != null) ...<Widget>[
            const SizedBox(height: AppSpacing.s8),
            Text(
              '${AppLocalizations.of(context).clientReservationsSeriesLabel}: '
              '${reservation.recurrence!.seriesName}',
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
            ),
          ],
          if (onEdit != null || onCancel != null) ...<Widget>[
            const SizedBox(height: AppSpacing.s16),
            Wrap(
              spacing: AppSpacing.s12,
              children: <Widget>[
                if (onEdit != null)
                  OutlinedButton(
                    onPressed: () => onEdit?.call(reservation),
                    child: Text(AppLocalizations.of(context).commonEditAction),
                  ),
                if (onCancel != null)
                  TextButton(
                    onPressed: () => onCancel?.call(reservation),
                    child: Text(
                      AppLocalizations.of(context).commonCancelAction,
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _LocationRow extends StatelessWidget {
  const _LocationRow({required this.label, required this.address});

  final String label;
  final String address;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SizedBox(
          width: 80,
          child: Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
          ),
        ),
        const SizedBox(width: AppSpacing.s8),
        Expanded(
          child: Text(address, style: Theme.of(context).textTheme.bodyMedium),
        ),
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
        vertical: AppSpacing.s4,
      ),
      decoration: BoxDecoration(
        color: AppColors.overlay,
        borderRadius: BorderRadius.circular(AppSpacing.s12),
      ),
      child: Text(label, style: Theme.of(context).textTheme.labelMedium),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.s24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Icon(
            Icons.event_available,
            size: AppSpacing.s48,
            color: AppColors.textSecondary,
          ),
          const SizedBox(height: AppSpacing.s16),
          Text(
            AppLocalizations.of(context).clientReservationsEmptyTitle,
            style: Theme.of(context).textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.s8),
          Text(
            AppLocalizations.of(context).clientReservationsEmptyDescription,
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.s24),
          AppPrimaryButton(
            label: AppLocalizations.of(context).clientReservationsCreateAction,
            onPressed: onCreate,
          ),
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
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.s24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Icon(
            Icons.error_outline,
            size: AppSpacing.s48,
            color: AppColors.textSecondary,
          ),
          const SizedBox(height: AppSpacing.s16),
          Text(
            message,
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.s16),
          AppPrimaryButton(
            label: AppLocalizations.of(context).retryAction,
            onPressed: onRetry,
          ),
        ],
      ),
    );
  }
}
