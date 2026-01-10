import 'package:flutter/material.dart';

import '../../../../../app/l10n/app_localizations_ext.dart';
import '../../../../../app/theme/semantic/app_spacing_semantics.dart';
import '../../../../../app/widgets/app_button.dart';
import '../../../../../app/widgets/app_state_view.dart';
import '../../../../../app/home/controller/trip_ui_state.dart';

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
      case RequestSubmittingState():
        return AppStateView(
          variant: AppStateViewVariant.loading,
          title: l10n.clientRequestingRideTitle,
          message: l10n.clientRequestingRideMessage,
        );
      case MatchingSearchingState():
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
      case MatchFailedState():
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
      case CanceledState():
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
      case DriverCanceledState():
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
      case RecoveryRequiredState():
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
      case NoActiveTrip():
      case PickupSelectionState():
      case DestinationSelectionState():
      case TripPreviewState():
      case AssignedPendingState():
      case DriverEnRouteState():
      case ArrivedAtPickupState():
      case InTripState():
      case ArrivedDestinationState():
      case FinalizationWindowState():
      case CompletedReceiptState():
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
