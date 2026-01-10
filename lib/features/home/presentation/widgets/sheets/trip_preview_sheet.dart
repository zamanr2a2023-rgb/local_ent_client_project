import 'package:flutter/material.dart';

import '../../../../../app/l10n/app_localizations_ext.dart';
import '../../../../../app/theme/semantic/app_spacing_semantics.dart';
import '../../../../../app/theme/typography.dart';
import '../../../../../app/widgets/app_button.dart';
import '../../../../../app/widgets/app_text_field.dart';
import '../../../../../app/home/controller/trip_ui_state.dart';

class TripPreviewSheet extends StatelessWidget {
  const TripPreviewSheet({
    super.key,
    required this.tripUiState,
    required this.pickupValue,
    required this.destinationValue,
    required this.onRequestTrip,
    required this.onBack,
    required this.isRequesting,
  });

  final TripUiState tripUiState;
  final String pickupValue;
  final String destinationValue;
  final VoidCallback onRequestTrip;
  final VoidCallback onBack;
  final bool isRequesting;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final canRequest = tripUiState is TripPreviewState && !isRequesting;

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
          Text(
            l10n.tripPreviewTitle,
            style: Theme.of(context).textTheme.title,
          ),
          SizedBox(height: AppSpacingSemantics.gapCompact),
          Text(
            l10n.tripRouteSummary(
              pickupValue.isEmpty ? l10n.pickupLabel : pickupValue,
              destinationValue.isEmpty
                  ? l10n.destinationLabel
                  : destinationValue,
            ),
            style: Theme.of(context).textTheme.body,
          ),
          SizedBox(height: AppSpacingSemantics.gapSection),
          AppTextField(
            labelText: l10n.pickupLabel,
            hintText: pickupValue.isEmpty ? l10n.pickupInputHint : pickupValue,
            prefixIcon: const Icon(Icons.my_location_outlined),
            enabled: false,
          ),
          SizedBox(height: AppSpacingSemantics.gapInline),
          AppTextField(
            labelText: l10n.destinationInputLabel,
            hintText: destinationValue.isEmpty
                ? l10n.destinationInputHint
                : destinationValue,
            prefixIcon: const Icon(Icons.place_outlined),
            enabled: false,
          ),
          SizedBox(height: AppSpacingSemantics.gapStack),
          AppButton(
            label: l10n.ctaRequestRide,
            onPressed: canRequest ? onRequestTrip : null,
            isLoading: isRequesting,
            isFullWidth: true,
          ),
          SizedBox(height: AppSpacingSemantics.gapInline),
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
}
