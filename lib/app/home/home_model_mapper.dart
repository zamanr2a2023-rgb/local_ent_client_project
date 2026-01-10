import 'dart:developer';

import '../l10n/app_localizations.dart';
import '../theme/app_sheet_tokens.dart';
import 'controller/trip_ui_state.dart';
import 'models/banner_model.dart';
import 'models/home_map_model.dart';
import 'models/map_overlay_model.dart';
import 'models/map_state.dart';
import 'models/primary_cta_model.dart';
import 'models/sheet_action_model.dart';
import 'models/sheet_model.dart';
import 'models/ui_event.dart';

enum HomeScrimMode {
  none,
  soft,
  strong,
}

enum HomeMapIntent {
  overview,
  pickupFocus,
  destinationFocus,
}

class HomeModel {
  const HomeModel({
    required this.map,
    required this.sheet,
    required this.snapPoints,
    required this.initialSnap,
    required this.scrimMode,
    required this.mapIntent,
    required this.mapOverlay,
  });

  final HomeMapModel map;
  final SheetModel sheet;
  final List<double> snapPoints;
  final double initialSnap;
  final HomeScrimMode scrimMode;
  final HomeMapIntent mapIntent;
  final MapOverlayModel mapOverlay;
}

HomeModel deriveHomeModel({
  required TripUiState state,
  required AppLocalizations l10n,
  required String pickupLabel,
  required String destinationLabel,
  required MapState mapState,
  required bool isMapAvailable,
  bool isRequesting = false,
  bool isCancelling = false,
}) {
  final snapPoints = AppSheetTokens.snapPoints;
  final initialSnap = _snapForState(state);
  final scrimMode = _scrimModeForSnap(initialSnap);
  final mapIntent = _mapIntentForState(state);
  final sheet = _sheetForState(
    state,
    l10n,
    pickupLabel,
    destinationLabel,
    isRequesting,
    isCancelling,
  );
  final banner = _bannerForState(state, l10n);
  final mapOverlay = _mapOverlayFor(
    sheet,
    banner,
    scrimMode != HomeScrimMode.none,
  );
  final map = HomeMapModel(
    state: mapState,
    isAvailable: isMapAvailable,
    snapPoints: snapPoints,
    isInteractionLocked: mapOverlay.isMapInteractionLocked,
  );

  log(
    'HomeModelMapper: state=${state.name} '
    'sheet=${sheet.id} '
    'snaps=${snapPoints.map((snap) => snap.toStringAsFixed(2)).join(',')} '
    'initial=${initialSnap.toStringAsFixed(2)} '
    'mapIntent=${mapIntent.name}.',
    name: 'HomeModelMapper',
  );

  return HomeModel(
    map: map,
    sheet: sheet,
    snapPoints: snapPoints,
    initialSnap: initialSnap,
    scrimMode: scrimMode,
    mapIntent: mapIntent,
    mapOverlay: mapOverlay,
  );
}

SheetModel _sheetForState(
  TripUiState state,
  AppLocalizations l10n,
  String pickupLabel,
  String destinationLabel,
  bool isRequesting,
  bool isCancelling,
) {
  final presentation = _presentationForSnap(_snapForState(state));

  switch (state) {
    case NoActiveTrip():
    case PickupSelectionState():
      return SheetModel(
        id: 'pickup-selection',
        presentation: presentation,
        title: l10n.selectPickupTitle,
        subtitle: l10n.selectPickupDescription,
        primaryCta: PrimaryCtaModel(
          id: 'confirm-pickup',
          label: l10n.confirmPickupCta,
          event: const PrimaryCtaTriggered(ctaId: 'confirm-pickup'),
        ),
        actions: [
          SheetActionModel(
            id: 'cancel-pickup',
            label: l10n.cancelAction,
            event: const SheetActionTriggered(actionId: 'cancel-pickup'),
          ),
        ],
      );
    case DestinationSelectionState():
      return SheetModel(
        id: 'destination-selection',
        presentation: presentation,
        title: l10n.selectDestinationTitle,
        subtitle: l10n.selectDestinationDescription,
        primaryCta: PrimaryCtaModel(
          id: 'confirm-destination',
          label: l10n.confirmDestinationCta,
          event: const PrimaryCtaTriggered(ctaId: 'confirm-destination'),
        ),
        actions: [
          SheetActionModel(
            id: 'back-to-pickup',
            label: l10n.backAction,
            event: const SheetActionTriggered(actionId: 'back-to-pickup'),
          ),
        ],
      );
    case TripPreviewState():
      final resolvedPickup =
          pickupLabel.isEmpty ? l10n.pickupLabel : pickupLabel;
      final resolvedDestination = destinationLabel.isEmpty
          ? l10n.destinationLabel
          : destinationLabel;
      return SheetModel(
        id: 'trip-preview',
        presentation: presentation,
        title: l10n.tripPreviewTitle,
        subtitle: l10n.tripRouteSummary(resolvedPickup, resolvedDestination),
        primaryCta: PrimaryCtaModel(
          id: 'request-ride',
          label: l10n.ctaRequestRide,
          event: const PrimaryCtaTriggered(ctaId: 'request-ride'),
          isEnabled: !isRequesting,
          isLoading: isRequesting,
        ),
        actions: [
          SheetActionModel(
            id: 'back-to-destination',
            label: l10n.backAction,
            event: const SheetActionTriggered(actionId: 'back-to-destination'),
            isEnabled: !isRequesting,
          ),
        ],
      );
    case RequestSubmittingState():
      return SheetModel(
        id: 'request-submitting',
        presentation: presentation,
        title: l10n.clientRequestingRideTitle,
        body: l10n.clientRequestingRideMessage,
      );
    case MatchingSearchingState():
      return SheetModel(
        id: 'matching-searching',
        presentation: presentation,
        title: l10n.clientRequestingRideTitle,
        body: l10n.clientRequestingRideMessage,
        actions: [
          SheetActionModel(
            id: 'cancel-request',
            label: l10n.cancelRequestCta,
            event: const SheetActionTriggered(actionId: 'cancel-request'),
            isEnabled: !isCancelling,
          ),
        ],
      );
    case AssignedPendingState():
    case DriverEnRouteState():
    case ArrivedAtPickupState():
    case InTripState():
    case ArrivedDestinationState():
    case FinalizationWindowState():
    case CompletedReceiptState():
      return SheetModel(
        id: 'trip-tracking',
        presentation: presentation,
        title: l10n.tripTrackingTitle,
      );
    case MatchFailedState():
      return SheetModel(
        id: 'match-failed',
        presentation: presentation,
        title: l10n.clientRequestFailedTitle,
        body: l10n.clientRequestFailedMessage,
        primaryCta: PrimaryCtaModel(
          id: 'retry-request',
          label: l10n.retryAction,
          event: const PrimaryCtaTriggered(ctaId: 'retry-request'),
          emphasis: PrimaryCtaEmphasis.neutral,
        ),
      );
    case CanceledState():
      return SheetModel(
        id: 'request-canceled',
        presentation: presentation,
        title: l10n.clientTripCancelledTitle,
        body: l10n.clientTripCancelledMessage,
        primaryCta: PrimaryCtaModel(
          id: 'reset-request',
          label: l10n.clientCancelTripResetCta,
          event: const PrimaryCtaTriggered(ctaId: 'reset-request'),
          emphasis: PrimaryCtaEmphasis.neutral,
        ),
      );
    case DriverCanceledState():
      return SheetModel(
        id: 'driver-canceled',
        presentation: presentation,
        title: l10n.clientTripCancelledByDriverTitle,
        body: l10n.clientTripCancelledByDriverMessage,
        primaryCta: PrimaryCtaModel(
          id: 'reset-request',
          label: l10n.clientCancelTripResetCta,
          event: const PrimaryCtaTriggered(ctaId: 'reset-request'),
          emphasis: PrimaryCtaEmphasis.neutral,
        ),
      );
    case RecoveryRequiredState():
      return SheetModel(
        id: 'recovery-required',
        presentation: presentation,
        title: l10n.tripTrackingTitle,
        body: l10n.tripDataUnavailableMessage,
        primaryCta: PrimaryCtaModel(
          id: 'retry-request',
          label: l10n.retryAction,
          event: const PrimaryCtaTriggered(ctaId: 'retry-request'),
          emphasis: PrimaryCtaEmphasis.neutral,
        ),
      );
  }
}

BannerModel? _bannerForState(TripUiState state, AppLocalizations l10n) {
  switch (state) {
    case MatchFailedState():
      return BannerModel(
        id: 'match-failed',
        title: l10n.clientRequestFailedTitle,
        message: l10n.clientRequestFailedMessage,
        tone: BannerTone.critical,
        dismissEvent: const BannerDismissed(bannerId: 'match-failed'),
      );
    case CanceledState():
      return BannerModel(
        id: 'request-canceled',
        title: l10n.clientTripCancelledTitle,
        message: l10n.clientTripCancelledMessage,
        tone: BannerTone.warning,
        dismissEvent: const BannerDismissed(bannerId: 'request-canceled'),
      );
    case DriverCanceledState():
      return BannerModel(
        id: 'driver-canceled',
        title: l10n.clientTripCancelledByDriverTitle,
        message: l10n.clientTripCancelledByDriverMessage,
        tone: BannerTone.warning,
        dismissEvent: const BannerDismissed(bannerId: 'driver-canceled'),
      );
    case RecoveryRequiredState():
      return BannerModel(
        id: 'recovery-required',
        title: l10n.tripTrackingTitle,
        message: l10n.tripDataUnavailableMessage,
        tone: BannerTone.critical,
        dismissEvent: const BannerDismissed(bannerId: 'recovery-required'),
      );
    case NoActiveTrip():
    case PickupSelectionState():
    case DestinationSelectionState():
    case TripPreviewState():
    case RequestSubmittingState():
    case MatchingSearchingState():
    case AssignedPendingState():
    case DriverEnRouteState():
    case ArrivedAtPickupState():
    case InTripState():
    case ArrivedDestinationState():
    case FinalizationWindowState():
    case CompletedReceiptState():
      return null;
  }
}

MapOverlayModel _mapOverlayFor(
  SheetModel? sheet,
  BannerModel? banner,
  bool isMapInteractionLocked,
) {
  final mode = switch ((sheet, banner)) {
    (null, null) => MapOverlayMode.hidden,
    (null, _) => MapOverlayMode.bannerOnly,
    (_, null) => MapOverlayMode.sheetOnly,
    (_, _) => MapOverlayMode.combined,
  };

  return MapOverlayModel(
    mode: mode,
    sheet: sheet,
    banner: banner,
    isMapInteractionLocked: isMapInteractionLocked,
  );
}

SheetPresentation _presentationForSnap(double snap) {
  if ((snap - AppSheetTokens.collapsed).abs() <=
      AppSheetTokens.snapTolerance) {
    return SheetPresentation.collapsed;
  }
  if ((snap - AppSheetTokens.peek).abs() <= AppSheetTokens.snapTolerance) {
    return SheetPresentation.peek;
  }
  if ((snap - AppSheetTokens.half).abs() <= AppSheetTokens.snapTolerance) {
    return SheetPresentation.half;
  }
  return SheetPresentation.full;
}

double _snapForState(TripUiState state) {
  return switch (state) {
    NoActiveTrip() ||
    PickupSelectionState() ||
    DestinationSelectionState() ||
    TripPreviewState() =>
      AppSheetTokens.peek,
    RequestSubmittingState() || MatchingSearchingState() || AssignedPendingState() =>
      AppSheetTokens.half,
    DriverEnRouteState() ||
    ArrivedAtPickupState() ||
    InTripState() ||
    ArrivedDestinationState() ||
    FinalizationWindowState() ||
    CompletedReceiptState() =>
      AppSheetTokens.full,
    CanceledState() ||
    DriverCanceledState() ||
    MatchFailedState() ||
    RecoveryRequiredState() =>
      AppSheetTokens.peek,
  };
}

HomeScrimMode _scrimModeForSnap(double snap) {
  if ((snap - AppSheetTokens.full).abs() <= AppSheetTokens.snapTolerance) {
    return HomeScrimMode.strong;
  }
  if ((snap - AppSheetTokens.half).abs() <= AppSheetTokens.snapTolerance) {
    return HomeScrimMode.soft;
  }
  return HomeScrimMode.none;
}

HomeMapIntent _mapIntentForState(TripUiState state) {
  return switch (state) {
    NoActiveTrip() => HomeMapIntent.overview,
    PickupSelectionState() ||
    DestinationSelectionState() ||
    TripPreviewState() ||
    RequestSubmittingState() ||
    MatchingSearchingState() ||
    AssignedPendingState() ||
    DriverEnRouteState() ||
    ArrivedAtPickupState() =>
      HomeMapIntent.pickupFocus,
    InTripState() ||
    ArrivedDestinationState() ||
    FinalizationWindowState() ||
    CompletedReceiptState() =>
      HomeMapIntent.destinationFocus,
    CanceledState() ||
    DriverCanceledState() ||
    MatchFailedState() ||
    RecoveryRequiredState() =>
      HomeMapIntent.overview,
  };
}
