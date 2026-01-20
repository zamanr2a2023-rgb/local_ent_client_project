import 'package:flutter/material.dart';

import '../../../../../app/home/models/ui_event.dart';
import '../../../../../app/l10n/app_localizations_ext.dart';
import '../../../../../app/l10n/number_formatters.dart';
import '../../../../../app/theme/semantic/app_spacing_semantics.dart';
import '../../../../../app/widgets/app_banner.dart';
import '../../../../../app/widgets/app_button.dart';
import '../../../../../app/widgets/app_state_view.dart';
import '../../../../profiles/domain/entities/user_profile.dart';
import '../../../../fleet/domain/entities/vehicle.dart';
import '../../../../trips/domain/entities/extension_request_status.dart';
import '../../../../trips/domain/entities/trip.dart';
import '../../../../trips/domain/entities/trip_status.dart';
import '../../../../trips/presentation/tokens/trip_status_presentation.dart';
import '../../../../trips/presentation/widgets/trip_status_timeline.dart';
import '../../../../trips/presentation/widgets/trip_tracking_card.dart';
import '../../../../../app/home/models/driver_details_status.dart';

class TripTrackingSheetData {
  const TripTrackingSheetData({
    required this.driverDetailsStatus,
    required this.canRequestExtension,
    required this.isCancelling,
    required this.cancelFailed,
    this.trip,
    this.driverProfile,
    this.vehicle,
  });

  final Trip? trip;
  final UserProfile? driverProfile;
  final Vehicle? vehicle;
  final DriverDetailsStatus driverDetailsStatus;
  final bool canRequestExtension;
  final bool isCancelling;
  final bool cancelFailed;
}

class TripTrackingSheet extends StatefulWidget {
  const TripTrackingSheet({
    super.key,
    required this.data,
    required this.onEvent,
  });

  final TripTrackingSheetData data;
  final ValueChanged<UiEvent> onEvent;

  @override
  State<TripTrackingSheet> createState() => _TripTrackingSheetState();
}

class _TripTrackingSheetState extends State<TripTrackingSheet> {
  static const TripStatusPresentationTokens _tripStatusPresentationTokens =
      TripStatusPresentationTokens();

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final trip = data.trip;
    final l10n = context.l10n;
    if (trip == null) {
      return AppStateView(
        variant: AppStateViewVariant.empty,
        title: l10n.tripTrackingTitle,
        message: l10n.tripDataUnavailableMessage,
      );
    }
    if (trip.status == TripStatus.inTrip) {
      return _InTripTrackingView(
        trip: trip,
        isCancelling: data.isCancelling,
        cancelFailed: data.cancelFailed,
        onEvent: widget.onEvent,
      );
    }
    final statusPresentation = _tripStatusPresentationTokens.resolve(
      trip.status,
    );
    final statusLabel = statusPresentation.localizedLabel(l10n);
    final details = <TripTrackingDetail>[];
    final driverProfile = data.driverProfile;
    if (driverProfile != null) {
      details.add(
        TripTrackingDetail(
          label: l10n.driverNameLabel,
          value: driverProfile.displayName,
        ),
      );
    }
    final vehicle = data.vehicle;
    if (vehicle != null) {
      details.add(
        TripTrackingDetail(
          label: l10n.vehicleInfoLabel,
          value: l10n.vehicleLabel(
            '${vehicle.make} ${vehicle.model}',
            vehicle.licensePlate,
          ),
        ),
      );
    }
    details.addAll(_buildMetricDetails(context, trip));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppBanner(
          title: statusLabel,
          message: l10n.tripStatusLabelValue(statusLabel),
          tone: statusPresentation.tone,
        ),
        SizedBox(height: AppSpacingSemantics.gapStack),
        TripTrackingCard(
          title: l10n.tripTrackingTitle,
          statusLabel: l10n.tripStatusLabel,
          statusValue: statusLabel,
          timeline: TripStatusTimeline(
            items: _tripStatusPresentationTokens.timeline(trip.status),
          ),
          details: details,
          footer: _buildTrackingFooter(context, data),
        ),
      ],
    );
  }

  Widget? _buildTrackingFooter(
    BuildContext context,
    TripTrackingSheetData data,
  ) {
    final extensionContent = _buildExtensionFooter(context, data);
    final cancelContent = _buildCancelFooter(context, data);
    if (extensionContent == null && cancelContent == null) {
      return null;
    }
    switch (data.driverDetailsStatus) {
      case DriverDetailsStatus.loading:
        return _buildFooterSection(context, [
          Text(
            context.l10n.driverDetailsLoadingMessage,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          ..._buildFooterContent(extensionContent, cancelContent),
        ]);
      case DriverDetailsStatus.error:
        return _buildFooterSection(context, [
          Text(
            context.l10n.driverDetailsFailedMessage,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.error,
            ),
          ),
          SizedBox(height: AppSpacingSemantics.gapInline),
          AppButton(
            label: context.l10n.retryAction,
            onPressed: () => widget.onEvent(
              const SheetActionTriggered(actionId: 'retry-driver-details'),
            ),
            variant: AppButtonVariant.secondary,
            isFullWidth: true,
          ),
          ..._buildFooterContent(extensionContent, cancelContent),
        ]);
      case DriverDetailsStatus.idle:
        return _buildFooterSection(context, [
          Text(
            context.l10n.tripDataUnavailableMessage,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          ..._buildFooterContent(extensionContent, cancelContent),
        ]);
      case DriverDetailsStatus.ready:
        return _buildFooterSection(
          context,
          _buildFooterContent(extensionContent, cancelContent),
        );
    }
  }

  List<Widget> _buildFooterContent(
    Widget? extensionContent,
    Widget? cancelContent,
  ) {
    final items = <Widget>[];
    if (extensionContent != null) {
      items.add(SizedBox(height: AppSpacingSemantics.gapInline));
      items.add(extensionContent);
    }
    if (cancelContent != null) {
      items.add(SizedBox(height: AppSpacingSemantics.gapInline));
      items.add(cancelContent);
    }
    return items;
  }

  Widget? _buildCancelFooter(BuildContext context, TripTrackingSheetData data) {
    final trip = data.trip;
    if (trip == null || !_canCancelTrip(trip.status)) {
      return null;
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (data.cancelFailed)
          Text(
            context.l10n.clientCancelTripFailedMessage,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.error,
            ),
          ),
        if (data.cancelFailed) SizedBox(height: AppSpacingSemantics.gapInline),
        AppButton(
          label: context.l10n.clientCancelTripCta,
          isFullWidth: true,
          isLoading: data.isCancelling,
          variant: AppButtonVariant.danger,
          onPressed: data.isCancelling
              ? null
              : () => widget.onEvent(
                  const SheetActionTriggered(actionId: 'show-cancel-modal'),
                ),
        ),
      ],
    );
  }

  bool _canCancelTrip(TripStatus status) {
    return status == TripStatus.requested ||
        status == TripStatus.assigned ||
        status == TripStatus.accepted ||
        status == TripStatus.enRoute ||
        status == TripStatus.arrived ||
        status == TripStatus.inTrip;
  }

  Widget? _buildExtensionFooter(
    BuildContext context,
    TripTrackingSheetData data,
  ) {
    final trip = data.trip;
    if (trip == null) {
      return null;
    }
    final l10n = context.l10n;
    switch (trip.extensionStatus) {
      case ExtensionRequestStatus.requested:
        return Text(
          l10n.extensionRequestPendingMessage,
          style: Theme.of(context).textTheme.bodySmall,
        );
      case ExtensionRequestStatus.accepted:
        return Text(
          l10n.extensionRequestAcceptedMessage,
          style: Theme.of(context).textTheme.bodySmall,
        );
      case ExtensionRequestStatus.declined:
        return Text(
          l10n.extensionRequestDeclinedMessage,
          style: Theme.of(context).textTheme.bodySmall,
        );
      case ExtensionRequestStatus.expired:
        return Text(
          l10n.extensionRequestExpiredMessage,
          style: Theme.of(context).textTheme.bodySmall,
        );
      case ExtensionRequestStatus.none:
        break;
    }
    if (!data.canRequestExtension) {
      return null;
    }
    return AppButton(
      label: l10n.requestExtraTimeCta,
      onPressed: () => widget.onEvent(
        const SheetActionTriggered(actionId: 'request-extension'),
      ),
      isFullWidth: true,
      variant: AppButtonVariant.secondary,
    );
  }

  Widget _buildFooterSection(BuildContext context, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children,
    );
  }
}

List<TripTrackingDetail> _buildMetricDetails(BuildContext context, Trip trip) {
  final l10n = context.l10n;
  final durationMinutes = (trip.tripDurationSeconds / 60).floor();
  final distanceKm = trip.tripDistanceMeters / 1000;
  final formattedDistance = formatDecimal(context, distanceKm, 1);
  return [
    TripTrackingDetail(
      label: l10n.tripWaitingLabel,
      value: l10n.durationMinutesValue(trip.waitingMinutes),
    ),
    TripTrackingDetail(
      label: l10n.tripDurationLabel,
      value: l10n.durationMinutesValue(durationMinutes),
    ),
    TripTrackingDetail(
      label: l10n.tripDistanceLabel,
      value: l10n.distanceValue(formattedDistance),
    ),
  ];
}

class _InTripTrackingView extends StatelessWidget {
  const _InTripTrackingView({
    required this.trip,
    required this.isCancelling,
    required this.cancelFailed,
    required this.onEvent,
  });

  final Trip trip;
  final bool isCancelling;
  final bool cancelFailed;
  final ValueChanged<UiEvent> onEvent;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final etaValue = _etaValue(context, trip);
    final distanceValue = _distanceValue(context, trip);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppBanner(
          title: l10n.tripInTripTitle,
          message: l10n.tripStatusLabelValue(l10n.tripInTripTitle),
          tone: BannerTone.neutral,
        ),
        SizedBox(height: AppSpacingSemantics.gapStack),
        TripTrackingCard(
          title: l10n.tripInTripTitle,
          statusLabel: l10n.tripStatusLabel,
          statusValue: l10n.tripInTripTitle,
          timeline: TripStatusTimeline(
            items: _tripStatusPresentationTokens.timeline(trip.status),
          ),
          details: [
            TripTrackingDetail(
              label: l10n.tripInTripEtaLabel,
              value: etaValue,
            ),
            TripTrackingDetail(
              label: l10n.tripInTripDistanceLabel,
              value: distanceValue,
            ),
          ],
          footer: _buildInTripFooter(context),
        ),
      ],
    );
  }

  Widget? _buildInTripFooter(BuildContext context) {
    if (!cancelFailed && !isCancelling) {
      return AppButton(
        label: context.l10n.clientCancelTripCta,
        isFullWidth: true,
        isLoading: isCancelling,
        variant: AppButtonVariant.danger,
        onPressed: () => onEvent(
          const SheetActionTriggered(actionId: 'show-cancel-modal'),
        ),
      );
    }
    final children = <Widget>[];
    if (cancelFailed) {
      children.add(
        Text(
          context.l10n.clientCancelTripFailedMessage,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.error,
          ),
        ),
      );
      children.add(SizedBox(height: AppSpacingSemantics.gapInline));
    }
    children.add(
      AppButton(
        label: context.l10n.clientCancelTripCta,
        isFullWidth: true,
        isLoading: isCancelling,
        variant: AppButtonVariant.danger,
        onPressed: isCancelling
            ? null
            : () => onEvent(
                const SheetActionTriggered(actionId: 'show-cancel-modal'),
              ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );
  }

  String _etaValue(BuildContext context, Trip trip) {
    final minutes = (trip.tripDurationSeconds / 60).floor();
    if (minutes <= 0) {
      return '—';
    }
    return context.l10n.durationMinutesValue(minutes);
  }

  String _distanceValue(BuildContext context, Trip trip) {
    final distanceKm = trip.tripDistanceMeters / 1000;
    if (distanceKm <= 0) {
      return '—';
    }
    final formattedDistance = formatDecimal(context, distanceKm, 1);
    return context.l10n.distanceValue(formattedDistance);
  }
}
