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
    required this.onRetry,
    required this.onBackToHome,
    required this.onRequestAgain,
    required this.onClose,
    required this.isCancelling,
  });

  final TripUiState tripUiState;
  final VoidCallback onCancelRequest;
  final VoidCallback onRetry;
  final VoidCallback onBackToHome;
  final VoidCallback onRequestAgain;
  final VoidCallback onClose;
  final bool isCancelling;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    switch (tripUiState) {
      case RequestSubmittingState():
        return AppStateView(
          variant: AppStateViewVariant.loading,
          title: l10n.clientRequestSubmittingTitle,
          message: l10n.clientRequestSubmittingMessage,
          action: AppButton(
            label: l10n.cancelRequestCta,
            onPressed:
                isCancelling
                    ? null
                    : () {
                      debugPrint(
                        'RequestingTripSheet: cancel request tapped while submitting.',
                      );
                      onCancelRequest();
                    },
            variant: AppButtonVariant.secondary,
            isFullWidth: true,
          ),
        );
      case MatchingSearchingState():
        return AppStateView(
          variant: AppStateViewVariant.loading,
          title: l10n.clientSearchingDriverTitle,
          message: l10n.clientSearchingDriverMessage,
          action: AppButton(
            label: l10n.cancelRequestCta,
            onPressed: isCancelling ? null : onCancelRequest,
            variant: AppButtonVariant.secondary,
            isFullWidth: true,
          ),
        );
      case MatchFailedState():
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppStateView(
              variant: AppStateViewVariant.error,
              title: l10n.clientRequestFailedTitle,
              message: l10n.clientRequestFailedMessage,
            ),
            SizedBox(height: AppSpacingSemantics.gapStack),
            AppButton(
              label: l10n.retryAction,
              onPressed: onRetry,
              isFullWidth: true,
            ),
            SizedBox(height: AppSpacingSemantics.gapInline),
            AppButton(
              label: l10n.clientBackToHomeCta,
              onPressed: onBackToHome,
              variant: AppButtonVariant.secondary,
              isFullWidth: true,
            ),
          ],
        );
      case CanceledState():
        return AppStateView(
          variant: AppStateViewVariant.empty,
          action: AppButton(
            label: l10n.clientCancelTripResetCta,
            onPressed: onBackToHome,
            variant: AppButtonVariant.secondary,
            isFullWidth: true,
          ),
        );
      case DriverCanceledState():
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppStateView(
              variant: AppStateViewVariant.empty,
              title: l10n.clientTripCancelledByDriverTitle,
              message: l10n.clientTripCancelledByDriverMessage,
            ),
            SizedBox(height: AppSpacingSemantics.gapStack),
            AppButton(
              label: l10n.clientRequestAgainCta,
              onPressed: onRequestAgain,
              isFullWidth: true,
            ),
            SizedBox(height: AppSpacingSemantics.gapInline),
            AppButton(
              label: l10n.clientCloseCta,
              onPressed: onClose,
              variant: AppButtonVariant.secondary,
              isFullWidth: true,
            ),
          ],
        );
      case RecoveryRequiredState():
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppStateView(
              variant: AppStateViewVariant.error,
              title: l10n.recoveryRequiredTitle,
              message: l10n.recoveryRequiredMessage,
            ),
            SizedBox(height: AppSpacingSemantics.gapStack),
            AppButton(
              label: l10n.retryAction,
              onPressed: onRetry,
              isFullWidth: true,
            ),
            SizedBox(height: AppSpacingSemantics.gapInline),
            AppButton(
              label: l10n.clientBackToHomeCta,
              onPressed: onBackToHome,
              variant: AppButtonVariant.secondary,
              isFullWidth: true,
            ),
          ],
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
