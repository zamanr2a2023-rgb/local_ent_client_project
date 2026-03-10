import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../app/ui/components/app_button.dart';
import '../../../../app/presentation/widgets/settings_action_button.dart';
import '../../../../core/domain/entities/sort_order.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../events/domain/entities/scheduled_event.dart';
import '../../../trips/domain/entities/reservation.dart';
import '../providers/driver_daily_events_provider.dart';

class DriverDailyEventsScreen extends ConsumerWidget {
  const DriverDailyEventsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(driverDailyEventsProvider);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l10n.driverDailyEventsTitle),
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
    DriverDailyEventsState state,
  ) {
    final l10n = AppLocalizations.of(context);
    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.errorMessage != null) {
      return _ErrorState(
        message: state.errorMessage!,
        onRetry: () => ref.read(driverDailyEventsProvider.notifier).load(),
      );
    }
    if (state.events.isEmpty && state.reservations.isEmpty) {
      return _EmptyState(
        title: l10n.driverDailyEventsEmptyTitle,
        description: l10n.driverDailyEventsEmptyBody,
      );
    }

    return RefreshIndicator(
      onRefresh: () => ref.read(driverDailyEventsProvider.notifier).load(),
      child: CustomScrollView(
        slivers: _buildSlivers(
          state,
          l10n,
          onSortOrderChanged: (order) {
            ref.read(driverDailyEventsProvider.notifier).updateSortOrder(order);
          },
        ),
      ),
    );
  }

  List<Widget> _buildSlivers(
    DriverDailyEventsState state,
    AppLocalizations l10n, {
    required ValueChanged<SortOrder> onSortOrderChanged,
  }) {
    final slivers = <Widget>[
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.s24,
          AppSpacing.s24,
          AppSpacing.s24,
          0,
        ),
        sliver: const SliverToBoxAdapter(
          child: _DayHeader(),
        ),
      ),
      SliverPadding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s24,
          vertical: AppSpacing.s16,
        ),
        sliver: SliverToBoxAdapter(
          child: _SortOrderSelector(
            sortOrder: state.sortOrder,
            onChanged: onSortOrderChanged,
          ),
        ),
      ),
    ];

    if (state.events.isNotEmpty) {
      slivers.addAll(
        _buildSectionSlivers(
          title: l10n.driverDailyEventsSectionEvents,
          itemCount: state.events.length,
          itemBuilder: (context, index) {
            return _EventCard(event: state.events[index]);
          },
        ),
      );
    }

    if (state.reservations.isNotEmpty) {
      slivers.addAll(
        _buildSectionSlivers(
          title: l10n.driverDailyEventsSectionReservations,
          itemCount: state.reservations.length,
          itemBuilder: (context, index) {
            return _ReservationCard(reservation: state.reservations[index]);
          },
        ),
      );
    }

    slivers.add(
      const SliverToBoxAdapter(
        child: SizedBox(height: AppSpacing.s24),
      ),
    );

    return slivers;
  }

  List<Widget> _buildSectionSlivers({
    required String title,
    required int itemCount,
    required IndexedWidgetBuilder itemBuilder,
  }) {
    return <Widget>[
      const SliverToBoxAdapter(
        child: SizedBox(height: AppSpacing.s24),
      ),
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s24),
        sliver: SliverToBoxAdapter(
          child: _SectionTitle(title: title),
        ),
      ),
      const SliverToBoxAdapter(
        child: SizedBox(height: AppSpacing.s12),
      ),
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s24),
        sliver: SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.s16),
                child: itemBuilder(context, index),
              );
            },
            childCount: itemCount,
          ),
        ),
      ),
    ];
  }
}

class _DayHeader extends StatelessWidget {
  const _DayHeader();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final format = DateFormat.yMMMMd(
      Localizations.localeOf(context).toString(),
    );
    final label = format.format(DateTime.now());
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.driverDailyEventsHeadline,
          style: AppTypography.headline,
        ),
        const SizedBox(height: AppSpacing.s8),
        Text(
          label,
          style: AppTypography.bodySmall,
        ),
      ],
    );
  }
}

class _SortOrderSelector extends StatelessWidget {
  const _SortOrderSelector({
    required this.sortOrder,
    required this.onChanged,
  });

  final SortOrder sortOrder;
  final ValueChanged<SortOrder> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          l10n.driverDailyEventsSortLabel,
          style: AppTypography.bodySmall,
        ),
        DropdownButtonHideUnderline(
          child: DropdownButton<SortOrder>(
            value: sortOrder,
            style: AppTypography.bodySmall,
            onChanged: (value) {
              if (value == null) {
                return;
              }
              onChanged(value);
            },
            items: [
              DropdownMenuItem(
                value: SortOrder.descending,
                child: Text(l10n.driverDailyEventsSortNewest),
              ),
              DropdownMenuItem(
                value: SortOrder.ascending,
                child: Text(l10n.driverDailyEventsSortOldest),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: AppTypography.title,
    );
  }
}

class _EventCard extends StatelessWidget {
  const _EventCard({required this.event});

  final ScheduledEvent event;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final timeLabel = DateFormat.Hm(locale).format(event.scheduledAt);
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppSpacing.s16),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.s16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppSpacing.s16),
          border: Border.all(color: AppColors.divider),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.event_note, color: AppColors.icon),
                const SizedBox(width: AppSpacing.s8),
                Expanded(
                  child: Text(
                    event.title,
                    style: AppTypography.title,
                  ),
                ),
                Text(
                  timeLabel,
                  style: AppTypography.bodySmall,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s8),
            Text(
              event.message,
              style: AppTypography.body,
            ),
          ],
        ),
      ),
    );
  }
}

class _ReservationCard extends StatelessWidget {
  const _ReservationCard({required this.reservation});

  final Reservation reservation;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final timeLabel = DateFormat.Hm(locale).format(reservation.scheduledAt);
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppSpacing.s16),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.s16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppSpacing.s16),
          border: Border.all(color: AppColors.divider),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.directions_car, color: AppColors.icon),
                const SizedBox(width: AppSpacing.s8),
                Expanded(
                  child: Text(
                    reservation.transportType.name,
                    style: AppTypography.title,
                  ),
                ),
                Text(
                  timeLabel,
                  style: AppTypography.bodySmall,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s8),
            Text(
              reservation.pickup.address,
              style: AppTypography.body,
            ),
            const SizedBox(height: AppSpacing.s4),
            Text(
              reservation.destination.address,
              style: AppTypography.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.title,
    required this.description,
  });

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.event_busy, size: 48, color: AppColors.icon),
            const SizedBox(height: AppSpacing.s16),
            Text(
              title,
              style: AppTypography.title,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.s8),
            Text(
              description,
              style: AppTypography.body,
              textAlign: TextAlign.center,
            ),
          ],
        ),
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
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 48, color: AppColors.error),
            const SizedBox(height: AppSpacing.s16),
            Text(
              message,
              style: AppTypography.title,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.s16),
            AppPrimaryButton(
              label: l10n.retryAction,
              onPressed: () {
                developer.log(
                  'A repetir carregamento de eventos diários.',
                  name: 'DriverDailyEventsScreen',
                );
                onRetry();
              },
            ),
          ],
        ),
      ),
    );
  }
}
