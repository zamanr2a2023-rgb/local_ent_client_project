import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../app/presentation/widgets/settings_action_button.dart';
import '../../../../app/ui/components/technical_details/technical_details_section.dart';
import '../../../../core/presentation/formatters/display_identity_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../trips/domain/entities/trip.dart';
import '../../../trips/domain/entities/trip_payment_status.dart';
import '../../../trips/domain/entities/trip_state.dart';
import '../../../trips/domain/entities/trip_timeline_entry.dart';
import '../providers/driver_trip_detail_provider.dart';

class DriverTripDetailScreen extends ConsumerWidget {
  const DriverTripDetailScreen({
    required this.tripId,
    super.key,
  });

  final String tripId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final detail = ref.watch(driverTripDetailProvider(tripId));
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.driverTripDetailTitle),
        actions: [
          SettingsActionButton(tooltip: l10n.settingsAction),
        ],
      ),
      body: detail.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => _ErrorState(
          message: l10n.driverTripDetailLoadError,
          onRetry: () => ref.refresh(driverTripDetailProvider(tripId)),
        ),
        data: (data) {
          if (data == null) {
            return _EmptyState(
              title: l10n.driverTripDetailMissingTitle,
              description: l10n.driverTripDetailMissingBody,
            );
          }
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.s24),
            children: <Widget>[
              _TripSummaryCard(trip: data.trip),
              const SizedBox(height: AppSpacing.s16),
              _TripParticipantsCard(trip: data.trip),
              if ((data.trip.state == TripState.completed ||
                      data.trip.state == TripState.chargeApplied) &&
                  data.trip.payment.status != TripPaymentStatus.paid &&
                  data.trip.payment.status != TripPaymentStatus.none) ...[
                const SizedBox(height: AppSpacing.s16),
                _PaymentStatusCard(
                  status: data.trip.payment.status,
                  pendingTitle: l10n.tripPaymentPendingTitle,
                  pendingMessage: l10n.tripPaymentPendingMessage,
                  failedTitle: l10n.tripPaymentFailedTitle,
                  failedMessage: l10n.tripPaymentFailedMessage,
                ),
              ],
              const SizedBox(height: AppSpacing.s16),
              _TotalsCard(
                totalMinutes: data.totalMinutes,
                totalWaitMinutes: data.totalWaitMinutes,
                totalDistanceKm: data.totalDistanceKm,
              ),
              const SizedBox(height: AppSpacing.s16),
              _TimelineCard(timeline: data.timeline),
              const SizedBox(height: AppSpacing.s16),
              _TripTechnicalDetailsCard(trip: data.trip),
            ],
          );
        },
      ),
    );
  }
}

class _TripSummaryCard extends StatelessWidget {
  const _TripSummaryCard({required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _CardContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            l10n.driverTripDetailRouteTitle,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.s12),
          Text(
            '${trip.pickup.address} → ${trip.destination.address}',
            style: AppTypography.body,
          ),
          const SizedBox(height: AppSpacing.s16),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  _tripStatusLabel(l10n, trip.state),
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              _StatusPill(label: _tripStatusLabel(l10n, trip.state)),
            ],
          ),
        ],
      ),
    );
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

class _TripParticipantsCard extends StatelessWidget {
  const _TripParticipantsCard({required this.trip});

  static const DisplayIdentityFormatter _identityFormatter =
      DisplayIdentityFormatter();

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final clientIdentity = _identityFormatter.person(
      displayName: trip.clientSupport?.displayName,
      fullName: trip.participants.clientSummary?.displayName,
      phone: trip.clientSupport?.phone,
      id: trip.participants.clientId,
      referenceLabel: l10n.identityReferenceLabel,
      logContext: 'DriverTripDetailScreen',
    );
    final driverIdentity = _identityFormatter.person(
      displayName: trip.participants.driverSummary?.displayName,
      id: trip.participants.driverId,
      referenceLabel: l10n.identityReferenceLabel,
      logContext: 'DriverTripDetailScreen',
    );
    final vehicleIdentity = _identityFormatter.vehicle(
      plate: trip.participants.vehicleSummary?.plate,
      id: trip.participants.vehicleId,
      referenceLabel: l10n.identityReferenceLabel,
      logContext: 'DriverTripDetailScreen',
    );
    return _CardContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            l10n.tripParticipantsSectionTitle,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.s12),
          _ParticipantInfoRow(
            label: l10n.tripParticipantClientLabel,
            title: clientIdentity.title,
            subtitle: clientIdentity.subtitle,
          ),
          const SizedBox(height: AppSpacing.s8),
          _ParticipantInfoRow(
            label: l10n.tripParticipantDriverLabel,
            title: driverIdentity.title,
            subtitle: driverIdentity.subtitle,
          ),
          const SizedBox(height: AppSpacing.s8),
          _ParticipantInfoRow(
            label: l10n.tripParticipantVehicleLabel,
            title: vehicleIdentity.title,
            subtitle: vehicleIdentity.subtitle,
          ),
        ],
      ),
    );
  }
}

class _ParticipantInfoRow extends StatelessWidget {
  const _ParticipantInfoRow({
    required this.label,
    required this.title,
    this.subtitle,
  });

  final String label;
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text('$label: $title', style: AppTypography.bodySmall),
        if (subtitle != null && subtitle!.trim().isNotEmpty) ...[
          const SizedBox(height: AppSpacing.s4),
          Text(
            subtitle!,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ],
    );
  }
}

class _TripTechnicalDetailsCard extends StatelessWidget {
  const _TripTechnicalDetailsCard({required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return TechnicalDetailsSection(
      title: l10n.technicalDetailsTitle,
      copyTooltip: l10n.technicalDetailsCopyTooltip,
      copiedMessage: l10n.technicalDetailsCopiedMessage,
      items: <TechnicalDetailItem>[
        TechnicalDetailItem(
          label: l10n.technicalDetailsTripIdLabel,
          value: trip.id,
        ),
        TechnicalDetailItem(
          label: l10n.technicalDetailsClientIdLabel,
          value: trip.participants.clientId,
        ),
        TechnicalDetailItem(
          label: l10n.technicalDetailsDriverIdLabel,
          value: trip.participants.driverId ?? '',
        ),
        TechnicalDetailItem(
          label: l10n.technicalDetailsVehicleIdLabel,
          value: trip.participants.vehicleId ?? '',
        ),
      ],
    );
  }
}

class _TotalsCard extends StatelessWidget {
  const _TotalsCard({
    required this.totalMinutes,
    required this.totalWaitMinutes,
    required this.totalDistanceKm,
  });

  final int totalMinutes;
  final int totalWaitMinutes;
  final double totalDistanceKm;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final distanceFormat = NumberFormat.decimalPattern(locale);
    return _CardContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            l10n.driverTripDetailTotalsTitle,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.s12),
          _InfoRow(
            label: l10n.driverTripDetailTotalsTime,
            value: _formatDuration(totalMinutes, l10n),
          ),
          const SizedBox(height: AppSpacing.s8),
          _InfoRow(
            label: l10n.driverTripDetailTotalsDistance,
            value: l10n.driverTripDetailTotalsDistanceValue(
              distanceFormat.format(totalDistanceKm),
            ),
          ),
          const SizedBox(height: AppSpacing.s8),
          _InfoRow(
            label: l10n.driverTripDetailTotalsWaiting,
            value: _formatDuration(totalWaitMinutes, l10n),
          ),
        ],
      ),
    );
  }

  String _formatDuration(int minutes, AppLocalizations l10n) {
    if (minutes <= 0) {
      return l10n.driverTripDetailTotalsDurationValue('0');
    }
    final hours = minutes ~/ 60;
    final remainingMinutes = minutes % 60;
    if (hours > 0 && remainingMinutes > 0) {
      return l10n.driverTripDetailTotalsDurationWithHours(
        hours.toString(),
        remainingMinutes.toString(),
      );
    }
    if (hours > 0) {
      return l10n.driverTripDetailTotalsDurationHours(hours.toString());
    }
    return l10n.driverTripDetailTotalsDurationValue(
      remainingMinutes.toString(),
    );
  }
}

class _PaymentStatusCard extends StatelessWidget {
  const _PaymentStatusCard({
    required this.status,
    required this.pendingTitle,
    required this.pendingMessage,
    required this.failedTitle,
    required this.failedMessage,
  });

  final TripPaymentStatus status;
  final String pendingTitle;
  final String pendingMessage;
  final String failedTitle;
  final String failedMessage;

  @override
  Widget build(BuildContext context) {
    final isFailed = status == TripPaymentStatus.failed;
    return _CardContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isFailed ? failedTitle : pendingTitle,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.s8),
          Text(
            isFailed ? failedMessage : pendingMessage,
            style: AppTypography.body,
          ),
        ],
      ),
    );
  }
}

class _TimelineCard extends StatelessWidget {
  const _TimelineCard({required this.timeline});

  final List<TripTimelineEntry> timeline;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (timeline.isEmpty) {
      return _CardContainer(
        child: Text(
          l10n.driverTripDetailTimelineEmpty,
          style: AppTypography.body,
        ),
      );
    }
    final dateFormat = DateFormat.yMMMMd(
      Localizations.localeOf(context).toString(),
    ).add_Hm();
    return _CardContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            l10n.driverTripDetailTimelineTitle,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.s12),
          ...timeline.map(
            (entry) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.s12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Container(
                    width: AppSpacing.s8,
                    height: AppSpacing.s8,
                    margin: const EdgeInsets.only(top: AppSpacing.s4),
                    decoration: const BoxDecoration(
                      color: AppColors.brand,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          _tripStatusLabel(l10n, entry.state),
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: AppSpacing.s4),
                        Text(
                          dateFormat.format(entry.timestamp),
                          style: Theme.of(context).textTheme.labelMedium,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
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

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.titleSmall,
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

class _CardContainer extends StatelessWidget {
  const _CardContainer({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.s16),
        border: Border.all(color: AppColors.divider),
      ),
      child: child,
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
          mainAxisSize: MainAxisSize.min,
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
