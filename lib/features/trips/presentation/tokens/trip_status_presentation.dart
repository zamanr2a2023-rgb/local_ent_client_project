import 'dart:developer';

import 'package:flutter/material.dart';

import '../../../../app/widgets/app_banner.dart';
import '../../../../app/widgets/app_status_chip.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/trip_status.dart';

enum TripStatusTone { neutral, info, success, warning, danger }

enum TripStatusEmphasis { subtle, strong }

enum TripStatusIcon {
  request,
  assign,
  accept,
  enRoute,
  arrived,
  inTrip,
  destination,
  extension,
  finalized,
  charged,
  declined,
  cancelled,
  noShow,
}

enum TripStatusLabelKey {
  requested,
  assigned,
  accepted,
  enRoute,
  arrived,
  inTrip,
  atDestination,
  extensionWindow,
  finalized,
  charged,
  declined,
  cancelledByClient,
  cancelledByDriver,
  noShow,
}

enum TripStatusCtaKey {
  markEnRoute,
  markArrived,
  startTrip,
  markNoShow,
  arriveDestination,
  startExtensionWindow,
  finalizeTrip,
}

enum TripStatusTimelineState { completed, current, upcoming }

class TripStatusTimelineItem {
  const TripStatusTimelineItem({
    required this.presentation,
    required this.state,
  });

  final TripStatusPresentation presentation;
  final TripStatusTimelineState state;
}

class TripStatusToneColors {
  const TripStatusToneColors({required this.background, required this.foreground});

  final Color background;
  final Color foreground;
}

class TripStatusPresentation {
  const TripStatusPresentation({
    required this.labelKey,
    required this.tone,
    required this.icon,
    required this.emphasis,
    this.primaryCta,
    this.secondaryCta,
  });

  final TripStatusLabelKey labelKey;
  final TripStatusTone tone;
  final TripStatusIcon icon;
  final TripStatusEmphasis emphasis;
  final TripStatusCtaKey? primaryCta;
  final TripStatusCtaKey? secondaryCta;

  String localizedLabel(AppLocalizations l10n) => labelKey.localizedLabel(l10n);
}

class TripStatusPresentationTokens {
  const TripStatusPresentationTokens();

  TripStatusPresentation resolve(TripStatus status) {
    final presentation = _presentations[status];
    if (presentation != null) {
      return presentation;
    }
    log(
      'Missing trip status presentation for ${status.name}.',
      name: 'TripStatusPresentationTokens',
    );
    return _fallbackPresentation;
  }

  List<TripStatusTimelineItem> timeline(TripStatus status) {
    final flowIndex = _timelineFlow.indexOf(status);
    if (flowIndex == -1) {
      final presentation = resolve(status);
      return [
        TripStatusTimelineItem(
          presentation: presentation,
          state: TripStatusTimelineState.current,
        ),
      ];
    }
    final items = <TripStatusTimelineItem>[];
    for (var index = 0; index < _timelineFlow.length; index++) {
      final step = _timelineFlow[index];
      final state = index < flowIndex
          ? TripStatusTimelineState.completed
          : index == flowIndex
              ? TripStatusTimelineState.current
              : TripStatusTimelineState.upcoming;
      items.add(
        TripStatusTimelineItem(
          presentation: resolve(step),
          state: state,
        ),
      );
    }
    return items;
  }

  static const TripStatusPresentation _fallbackPresentation =
      TripStatusPresentation(
    labelKey: TripStatusLabelKey.requested,
    tone: TripStatusTone.neutral,
    icon: TripStatusIcon.request,
    emphasis: TripStatusEmphasis.subtle,
  );

  static const Map<TripStatus, TripStatusPresentation> _presentations = {
    TripStatus.requested: TripStatusPresentation(
      labelKey: TripStatusLabelKey.requested,
      tone: TripStatusTone.info,
      icon: TripStatusIcon.request,
      emphasis: TripStatusEmphasis.subtle,
    ),
    TripStatus.assigned: TripStatusPresentation(
      labelKey: TripStatusLabelKey.assigned,
      tone: TripStatusTone.info,
      icon: TripStatusIcon.assign,
      emphasis: TripStatusEmphasis.subtle,
    ),
    TripStatus.accepted: TripStatusPresentation(
      labelKey: TripStatusLabelKey.accepted,
      tone: TripStatusTone.info,
      icon: TripStatusIcon.accept,
      emphasis: TripStatusEmphasis.subtle,
      primaryCta: TripStatusCtaKey.markEnRoute,
    ),
    TripStatus.declined: TripStatusPresentation(
      labelKey: TripStatusLabelKey.declined,
      tone: TripStatusTone.danger,
      icon: TripStatusIcon.declined,
      emphasis: TripStatusEmphasis.strong,
    ),
    TripStatus.cancelledByClient: TripStatusPresentation(
      labelKey: TripStatusLabelKey.cancelledByClient,
      tone: TripStatusTone.danger,
      icon: TripStatusIcon.cancelled,
      emphasis: TripStatusEmphasis.strong,
    ),
    TripStatus.cancelledByDriver: TripStatusPresentation(
      labelKey: TripStatusLabelKey.cancelledByDriver,
      tone: TripStatusTone.danger,
      icon: TripStatusIcon.cancelled,
      emphasis: TripStatusEmphasis.strong,
    ),
    TripStatus.noShow: TripStatusPresentation(
      labelKey: TripStatusLabelKey.noShow,
      tone: TripStatusTone.warning,
      icon: TripStatusIcon.noShow,
      emphasis: TripStatusEmphasis.strong,
    ),
    TripStatus.enRoute: TripStatusPresentation(
      labelKey: TripStatusLabelKey.enRoute,
      tone: TripStatusTone.info,
      icon: TripStatusIcon.enRoute,
      emphasis: TripStatusEmphasis.subtle,
      primaryCta: TripStatusCtaKey.markArrived,
    ),
    TripStatus.arrived: TripStatusPresentation(
      labelKey: TripStatusLabelKey.arrived,
      tone: TripStatusTone.info,
      icon: TripStatusIcon.arrived,
      emphasis: TripStatusEmphasis.subtle,
      primaryCta: TripStatusCtaKey.startTrip,
      secondaryCta: TripStatusCtaKey.markNoShow,
    ),
    TripStatus.inTrip: TripStatusPresentation(
      labelKey: TripStatusLabelKey.inTrip,
      tone: TripStatusTone.success,
      icon: TripStatusIcon.inTrip,
      emphasis: TripStatusEmphasis.subtle,
      primaryCta: TripStatusCtaKey.arriveDestination,
    ),
    TripStatus.atDestination: TripStatusPresentation(
      labelKey: TripStatusLabelKey.atDestination,
      tone: TripStatusTone.success,
      icon: TripStatusIcon.destination,
      emphasis: TripStatusEmphasis.subtle,
      primaryCta: TripStatusCtaKey.startExtensionWindow,
    ),
    TripStatus.extensionWindow: TripStatusPresentation(
      labelKey: TripStatusLabelKey.extensionWindow,
      tone: TripStatusTone.warning,
      icon: TripStatusIcon.extension,
      emphasis: TripStatusEmphasis.strong,
      primaryCta: TripStatusCtaKey.finalizeTrip,
    ),
    TripStatus.finalized: TripStatusPresentation(
      labelKey: TripStatusLabelKey.finalized,
      tone: TripStatusTone.success,
      icon: TripStatusIcon.finalized,
      emphasis: TripStatusEmphasis.strong,
    ),
    TripStatus.charged: TripStatusPresentation(
      labelKey: TripStatusLabelKey.charged,
      tone: TripStatusTone.success,
      icon: TripStatusIcon.charged,
      emphasis: TripStatusEmphasis.strong,
    ),
  };

  static const List<TripStatus> _timelineFlow = [
    TripStatus.requested,
    TripStatus.assigned,
    TripStatus.accepted,
    TripStatus.enRoute,
    TripStatus.arrived,
    TripStatus.inTrip,
    TripStatus.atDestination,
    TripStatus.extensionWindow,
    TripStatus.finalized,
    TripStatus.charged,
  ];
}

extension TripStatusLabelKeyX on TripStatusLabelKey {
  String localizedLabel(AppLocalizations l10n) {
    switch (this) {
      case TripStatusLabelKey.requested:
        return l10n.tripStatusRequested;
      case TripStatusLabelKey.assigned:
        return l10n.tripStatusAssigned;
      case TripStatusLabelKey.accepted:
        return l10n.tripStatusAccepted;
      case TripStatusLabelKey.enRoute:
        return l10n.tripStatusArriving;
      case TripStatusLabelKey.arrived:
        return l10n.tripStatusArrived;
      case TripStatusLabelKey.inTrip:
        return l10n.tripStatusInProgress;
      case TripStatusLabelKey.atDestination:
        return l10n.tripStatusAtDestination;
      case TripStatusLabelKey.extensionWindow:
        return l10n.tripStatusExtensionWindow;
      case TripStatusLabelKey.finalized:
        return l10n.tripStatusFinalized;
      case TripStatusLabelKey.charged:
        return l10n.tripStatusCharged;
      case TripStatusLabelKey.declined:
        return l10n.tripStatusDeclined;
      case TripStatusLabelKey.cancelledByClient:
        return l10n.tripStatusCancelledClient;
      case TripStatusLabelKey.cancelledByDriver:
        return l10n.tripStatusCancelledDriver;
      case TripStatusLabelKey.noShow:
        return l10n.tripStatusNoShow;
    }
  }
}

extension TripStatusCtaKeyX on TripStatusCtaKey {
  String localizedLabel(AppLocalizations l10n) {
    switch (this) {
      case TripStatusCtaKey.markEnRoute:
        return l10n.driverMarkEnRouteCta;
      case TripStatusCtaKey.markArrived:
        return l10n.driverMarkArrivedCta;
      case TripStatusCtaKey.startTrip:
        return l10n.driverStartTripCta;
      case TripStatusCtaKey.markNoShow:
        return l10n.driverMarkNoShowCta;
      case TripStatusCtaKey.arriveDestination:
        return l10n.driverArriveDestinationCta;
      case TripStatusCtaKey.startExtensionWindow:
        return l10n.driverStartExtensionWindowCta;
      case TripStatusCtaKey.finalizeTrip:
        return l10n.driverFinalizeTripCta;
    }
  }
}

extension TripStatusToneX on TripStatusTone {
  AppStatusChipVariant toChipVariant() {
    switch (this) {
      case TripStatusTone.neutral:
        return AppStatusChipVariant.neutral;
      case TripStatusTone.info:
        return AppStatusChipVariant.info;
      case TripStatusTone.success:
        return AppStatusChipVariant.success;
      case TripStatusTone.warning:
        return AppStatusChipVariant.warning;
      case TripStatusTone.danger:
        return AppStatusChipVariant.error;
    }
  }

  AppBannerVariant toBannerVariant() {
    switch (this) {
      case TripStatusTone.neutral:
      case TripStatusTone.info:
        return AppBannerVariant.info;
      case TripStatusTone.success:
        return AppBannerVariant.info;
      case TripStatusTone.warning:
        return AppBannerVariant.warning;
      case TripStatusTone.danger:
        return AppBannerVariant.error;
    }
  }

  TripStatusToneColors colors(ColorScheme colorScheme) {
    switch (this) {
      case TripStatusTone.neutral:
        return TripStatusToneColors(
          background: colorScheme.surfaceContainerHigh,
          foreground: colorScheme.onSurfaceVariant,
        );
      case TripStatusTone.info:
        return TripStatusToneColors(
          background: colorScheme.primaryContainer,
          foreground: colorScheme.onPrimaryContainer,
        );
      case TripStatusTone.success:
        return TripStatusToneColors(
          background: colorScheme.tertiaryContainer,
          foreground: colorScheme.onTertiaryContainer,
        );
      case TripStatusTone.warning:
        return TripStatusToneColors(
          background: colorScheme.secondaryContainer,
          foreground: colorScheme.onSecondaryContainer,
        );
      case TripStatusTone.danger:
        return TripStatusToneColors(
          background: colorScheme.errorContainer,
          foreground: colorScheme.onErrorContainer,
        );
    }
  }
}

extension TripStatusEmphasisX on TripStatusEmphasis {
  AppStatusChipEmphasis toChipEmphasis() {
    switch (this) {
      case TripStatusEmphasis.subtle:
        return AppStatusChipEmphasis.subtle;
      case TripStatusEmphasis.strong:
        return AppStatusChipEmphasis.strong;
    }
  }
}

extension TripStatusIconX on TripStatusIcon {
  IconData toIconData() {
    switch (this) {
      case TripStatusIcon.request:
        return Icons.assignment_outlined;
      case TripStatusIcon.assign:
        return Icons.person_pin_circle_outlined;
      case TripStatusIcon.accept:
        return Icons.check_circle_outline;
      case TripStatusIcon.enRoute:
        return Icons.directions_car_outlined;
      case TripStatusIcon.arrived:
        return Icons.location_on_outlined;
      case TripStatusIcon.inTrip:
        return Icons.emoji_transportation_outlined;
      case TripStatusIcon.destination:
        return Icons.flag_outlined;
      case TripStatusIcon.extension:
        return Icons.timer_outlined;
      case TripStatusIcon.finalized:
        return Icons.check_circle;
      case TripStatusIcon.charged:
        return Icons.payments_outlined;
      case TripStatusIcon.declined:
        return Icons.block_outlined;
      case TripStatusIcon.cancelled:
        return Icons.cancel_outlined;
      case TripStatusIcon.noShow:
        return Icons.person_off_outlined;
    }
  }
}
