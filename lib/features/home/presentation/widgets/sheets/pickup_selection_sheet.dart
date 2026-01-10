import 'package:flutter/material.dart';

import '../../../../../app/l10n/app_localizations_ext.dart';
import '../../../../../app/theme/semantic/app_spacing_semantics.dart';
import '../../../../../app/theme/typography.dart';
import '../../../../../app/widgets/app_button.dart';
import '../../../../../app/widgets/app_text_field.dart';
import '../../../../../app/home/controller/trip_ui_state.dart';

class PickupSelectionSheet extends StatelessWidget {
  const PickupSelectionSheet({
    super.key,
    required this.tripUiState,
    required this.pickupValue,
    required this.onConfirmPickup,
    required this.onCancel,
  });

  final TripUiState tripUiState;
  final String pickupValue;
  final VoidCallback onConfirmPickup;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final canConfirm = tripUiState is PickupSelectionState ||
        tripUiState is NoActiveTrip;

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
            l10n.selectPickupTitle,
            style: Theme.of(context).textTheme.title,
          ),
          SizedBox(height: AppSpacingSemantics.gapCompact),
          Text(
            l10n.selectPickupDescription,
            style: Theme.of(context).textTheme.body,
          ),
          SizedBox(height: AppSpacingSemantics.gapSection),
          AppTextField(
            labelText: l10n.pickupLabel,
            hintText: pickupValue.isEmpty ? l10n.pickupInputHint : pickupValue,
            prefixIcon: const Icon(Icons.my_location_outlined),
            textInputAction: TextInputAction.next,
          ),
          SizedBox(height: AppSpacingSemantics.gapInline),
          Text(
            l10n.clientHomeDragMapHint,
            style: Theme.of(context).textTheme.caption,
          ),
          SizedBox(height: AppSpacingSemantics.gapStack),
          AppButton(
            label: l10n.confirmPickupCta,
            onPressed: canConfirm ? onConfirmPickup : null,
            isFullWidth: true,
          ),
          SizedBox(height: AppSpacingSemantics.gapInline),
          AppButton(
            label: l10n.cancelAction,
            onPressed: canConfirm ? onCancel : null,
            isFullWidth: true,
            variant: AppButtonVariant.secondary,
          ),
        ],
      ),
    );
  }
}
