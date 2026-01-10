import 'package:flutter/material.dart';

import '../../../../../app/l10n/app_localizations_ext.dart';
import '../../../../../app/theme/semantic/app_spacing_semantics.dart';
import '../../../../../app/widgets/app_button.dart';
import '../../../../../app/widgets/app_state_view.dart';
import '../../bloc/trip_ui_state.dart';

class RequestingTripSheet extends StatelessWidget {
  const RequestingTripSheet({
    super.key,
    required this.tripUiState,
    required this.onCancelRequest,
    required this.onReset,
    required this.isCancelling,
  });

  final TripUiState tripUiState;
  final VoidCallback onCancelRequest;
  final VoidCallback onReset;
  final bool isCancelling;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    switch (tripUiState) {
      case TripUiState.requestSubmitting:
        return AppStateView(
          variant: AppStateViewVariant.loading,
          title: l10n.clientRequestingRideTitle,
          message: l10n.clientRequestingRideMessage,
        );
      case TripUiState.matchingSearching:
        return AppStateView(
          variant: AppStateViewVariant.loading,
          title: l10n.clientRequestingRideTitle,
          message: l10n.clientRequestingRideMessage,
          action: AppButton(
            label: l10n.cancelRequestCta,
            onPressed: isCancelling ? null : onCancelRequest,
            variant: AppButtonVariant.secondary,
            isFullWidth: true,
          ),
        );
      case TripUiState.matchFailed:
        return AppStateView(
          variant: AppStateViewVariant.error,
          title: l10n.clientRequestFailedTitle,
          message: l10n.clientRequestFailedMessage,
          action: AppButton(
            label: l10n.retryAction,
            onPressed: onReset,
            variant: AppButtonVariant.secondary,
            isFullWidth: true,
          ),
        );
      case TripUiState.canceled:
        return AppStateView(
          variant: AppStateViewVariant.empty,
          title: l10n.clientTripCancelledTitle,
          message: l10n.clientTripCancelledMessage,
          action: AppButton(
            label: l10n.clientCancelTripResetCta,
            onPressed: onReset,
            variant: AppButtonVariant.secondary,
            isFullWidth: true,
          ),
        );
      case TripUiState.driverCanceled:
        return AppStateView(
          variant: AppStateViewVariant.empty,
          title: l10n.clientTripCancelledByDriverTitle,
          message: l10n.clientTripCancelledByDriverMessage,
          action: AppButton(
            label: l10n.clientCancelTripResetCta,
            onPressed: onReset,
            variant: AppButtonVariant.secondary,
            isFullWidth: true,
          ),
        );
      case TripUiState.recoveryRequired:
        return AppStateView(
          variant: AppStateViewVariant.error,
          title: l10n.tripTrackingTitle,
          message: l10n.tripDataUnavailableMessage,
          action: AppButton(
            label: l10n.retryAction,
            onPressed: onReset,
            variant: AppButtonVariant.secondary,
            isFullWidth: true,
          ),
        );
      case TripUiState.noActiveTrip:
      case TripUiState.pickupSelection:
      case TripUiState.destinationSelection:
      case TripUiState.tripPreview:
      case TripUiState.assignedPending:
      case TripUiState.driverEnRoute:
      case TripUiState.arrivedAtPickup:
      case TripUiState.inTrip:
      case TripUiState.arrivedDestination:
      case TripUiState.finalizationWindow:
      case TripUiState.completedReceipt:
        return Padding(
          padding: EdgeInsets.all(AppSpacingSemantics.gapSection),
          child: AppStateView(
            variant: AppStateViewVariant.loading,
            title: l10n.clientRequestingRideTitle,
            message: l10n.clientRequestingRideMessage,
          ),
        );
    }
  }
}
