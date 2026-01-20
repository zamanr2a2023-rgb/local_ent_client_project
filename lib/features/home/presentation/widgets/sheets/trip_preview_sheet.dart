import 'package:flutter/material.dart';

import '../../../domain/entities/trip_preview.dart';
import '../../../../../app/home/models/sheet_model.dart';
import '../../../../../app/l10n/app_localizations_ext.dart';
import '../../../../../app/l10n/number_formatters.dart';
import '../../../../../app/theme/semantic/app_spacing_semantics.dart';
import '../../../../../app/widgets/app_button.dart';
import '../../../../../app/home/controller/trip_ui_state.dart';

class TripPreviewSheet extends StatelessWidget {
  const TripPreviewSheet({
    super.key,
    required this.tripUiState,
    required this.data,
    required this.onRequestTrip,
    required this.onEditPickup,
    required this.onEditDestination,
    required this.onBack,
    required this.isRequesting,
  });

  final TripUiState tripUiState;
  final TripPreviewSheetData? data;
  final VoidCallback onRequestTrip;
  final VoidCallback onEditPickup;
  final VoidCallback onEditDestination;
  final VoidCallback onBack;
  final bool isRequesting;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final canRequest = tripUiState is TripPreviewState && !isRequesting;
    final previewData =
        data ??
        TripPreviewSheetData(
          pickupLabel: tripUiState.pickupLabel.isNotEmpty
              ? tripUiState.pickupLabel
              : l10n.unavailableMessage,
          destinationLabel: tripUiState.destinationLabel.isNotEmpty
              ? tripUiState.destinationLabel
              : l10n.unavailableMessage,
          estimate: tripUiState.previewEstimate,
          cancellationPolicy: tripUiState.previewCancellationPolicy,
          availableDriversCount: tripUiState.drivers.length,
          isMockData: tripUiState.isMockData,
          isEstimating: tripUiState.isEstimating,
          isOnline: tripUiState.mapStatus == TripUiMapStatus.ready,
        );

    if (data == null) {
      debugPrint(
        'TripPreviewSheet: preview data missing; rendering fallback values.',
      );
    }

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacingSemantics.gapSection,
        0,
        AppSpacingSemantics.gapSection,
        AppSpacingSemantics.gapSection,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Scrollable content
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Mock data disclaimer banner
                  if (previewData.isMockData)
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(AppSpacingSemantics.gapInline),
                      decoration: BoxDecoration(
                        color: Theme.of(
                          context,
                        ).colorScheme.surfaceContainerHigh,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        l10n.tripPreviewMockDataDisclaimer,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  if (previewData.isMockData)
                    SizedBox(height: AppSpacingSemantics.gapStack),

                  // Loading state when estimating
                  if (previewData.isEstimating)
                    Center(
                      child: Padding(
                        padding: EdgeInsets.all(AppSpacingSemantics.gapStack),
                        child: Column(
                          children: [
                            const CircularProgressIndicator(),
                            SizedBox(height: AppSpacingSemantics.gapInline),
                            Text(l10n.estimatingMessage),
                          ],
                        ),
                      ),
                    )
                  else
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Pickup location
                        _LocationBlock(
                          icon: Icons.my_location_outlined,
                          label: l10n.pickupLabel,
                          value: previewData.pickupLabel,
                        ),
                        SizedBox(height: AppSpacingSemantics.gapInline),

                        // Destination location
                        _LocationBlock(
                          icon: Icons.place_outlined,
                          label: l10n.destinationInputLabel,
                          value: previewData.destinationLabel,
                        ),
                        SizedBox(height: AppSpacingSemantics.gapStack),

                        AppButton(
                          label: l10n.editPickupAction,
                          onPressed: isRequesting ? null : onEditPickup,
                          isFullWidth: true,
                          variant: AppButtonVariant.secondary,
                        ),
                        SizedBox(height: AppSpacingSemantics.gapInline),
                        AppButton(
                          label: l10n.editDestinationAction,
                          onPressed: isRequesting ? null : onEditDestination,
                          isFullWidth: true,
                          variant: AppButtonVariant.secondary,
                        ),
                        SizedBox(height: AppSpacingSemantics.gapStack),

                        // Fare estimate
                        if (previewData.estimate != null)
                          _PreviewDetailRow(
                            label: l10n.tripPreviewEstimatedFareLabel,
                            value: formatCurrency(
                              context,
                              previewData.estimate!.totalPrice,
                            ),
                          )
                        else if (!previewData.isOnline)
                          _PreviewDetailRow(
                            label: l10n.tripPreviewEstimatedFareLabel,
                            value: '—',
                          )
                        else
                          _PreviewDetailRow(
                            label: l10n.tripPreviewEstimatedFareLabel,
                            value: l10n.unavailableMessage,
                          ),
                        SizedBox(height: AppSpacingSemantics.gapInline),

                        // ETA to pickup
                        if (previewData.estimate != null)
                          _PreviewDetailRow(
                            label: l10n.tripPreviewEstimatedEtaLabel,
                            value: _formatDuration(
                              previewData.estimate!.duration,
                            ),
                          )
                        else if (!previewData.isOnline)
                          _PreviewDetailRow(
                            label: l10n.tripPreviewEstimatedEtaLabel,
                            value: '—',
                          )
                        else
                          _PreviewDetailRow(
                            label: l10n.tripPreviewEstimatedEtaLabel,
                            value: l10n.unavailableMessage,
                          ),
                        SizedBox(height: AppSpacingSemantics.gapInline),

                        // Available drivers
                        _PreviewDetailRow(
                          label: l10n.tripPreviewDriversAvailableLabel,
                          value: '${previewData.availableDriversCount}',
                        ),
                        SizedBox(height: AppSpacingSemantics.gapStack),

                        // Cancellation policy disclosure
                        if (previewData.cancellationPolicy != null)
                          _CancellationPolicyDisclosure(
                            policy: previewData.cancellationPolicy!,
                          )
                        else
                          Padding(
                            padding: EdgeInsets.symmetric(
                              vertical: AppSpacingSemantics.gapInline,
                            ),
                            child: Text(
                              l10n.tripPreviewCancellationPolicyLabel,
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                          ),
                        SizedBox(height: AppSpacingSemantics.gapStack),
                      ],
                    ),
                ],
              ),
            ),
          ),

          // Fixed buttons at bottom
          AppButton(
            label: l10n.ctaRequestRide,
            onPressed: canRequest ? onRequestTrip : null,
            isLoading: isRequesting,
            isFullWidth: true,
          ),
          SizedBox(height: AppSpacingSemantics.gapInline),

          // Back button
          AppButton(
            label: l10n.backAction,
            onPressed: isRequesting ? null : onBack,
            isFullWidth: true,
            variant: AppButtonVariant.secondary,
          ),
        ],
      ),
    );
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    if (minutes > 0) {
      return '${minutes}m';
    }
    return '${seconds}s';
  }
}

/// Display a location (pickup or destination) with icon and address
class _LocationBlock extends StatelessWidget {
  const _LocationBlock({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(AppSpacingSemantics.gapInline),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20),
          SizedBox(width: AppSpacingSemantics.gapInline),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: Theme.of(context).textTheme.labelSmall),
                SizedBox(height: 2),
                Text(
                  value,
                  style: Theme.of(context).textTheme.bodyMedium,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Display a single detail row (fare, ETA, etc.)
class _PreviewDetailRow extends StatelessWidget {
  const _PreviewDetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodyMedium),
        Text(value, style: Theme.of(context).textTheme.titleSmall),
      ],
    );
  }
}

/// Expandable cancellation policy disclosure
class _CancellationPolicyDisclosure extends StatefulWidget {
  const _CancellationPolicyDisclosure({required this.policy});

  final HomeTripCancellationPolicy policy;

  @override
  State<_CancellationPolicyDisclosure> createState() =>
      _CancellationPolicyDisclosureState();
}

class _CancellationPolicyDisclosureState
    extends State<_CancellationPolicyDisclosure> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final minutes = widget.policy.freeCancellationWindow.inMinutes;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () => setState(() => _isExpanded = !_isExpanded),
          child: Container(
            padding: EdgeInsets.all(AppSpacingSemantics.gapInline),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainer,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.tripPreviewCancellationPolicyLabel,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      SizedBox(height: 4),
                      Text(
                        l10n.tripPreviewCancellationPolicySummary(minutes),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Icon(_isExpanded ? Icons.expand_less : Icons.expand_more),
              ],
            ),
          ),
        ),
        if (_isExpanded)
          Padding(
            padding: EdgeInsets.only(top: AppSpacingSemantics.gapInline),
            child: Text(
              l10n.tripPreviewCancellationPolicyDetails,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
      ],
    );
  }
}
