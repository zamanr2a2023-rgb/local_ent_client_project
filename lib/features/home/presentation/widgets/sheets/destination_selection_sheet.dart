import 'package:flutter/material.dart';

import '../../../../../app/l10n/app_localizations_ext.dart';
import '../../../../../app/theme/semantic/app_spacing_semantics.dart';
import '../../../../../app/theme/typography.dart';
import '../../../../../app/widgets/app_button.dart';
import '../../../../../app/widgets/app_text_field.dart';
import '../../../../../app/home/controller/trip_ui_state.dart';

class DestinationSelectionSheet extends StatelessWidget {
  const DestinationSelectionSheet({
    super.key,
    required this.tripUiState,
    required this.destinationValue,
    required this.onConfirmDestination,
    required this.onBack,
  });

  final TripUiState tripUiState;
  final String destinationValue;
  final VoidCallback onConfirmDestination;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final canConfirm = tripUiState is DestinationSelectionState;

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
            l10n.selectDestinationTitle,
            style: Theme.of(context).textTheme.title,
          ),
          SizedBox(height: AppSpacingSemantics.gapCompact),
          Text(
            l10n.selectDestinationDescription,
            style: Theme.of(context).textTheme.body,
          ),
          SizedBox(height: AppSpacingSemantics.gapSection),
          AppTextField(
            labelText: l10n.destinationInputLabel,
            hintText: destinationValue.isEmpty
                ? l10n.destinationInputHint
                : destinationValue,
            helperText: l10n.destinationInputHelper,
            prefixIcon: const Icon(Icons.place_outlined),
            textInputAction: TextInputAction.done,
          ),
          SizedBox(height: AppSpacingSemantics.gapInline),
          Text(
            l10n.clientHomeDragMapHint,
            style: Theme.of(context).textTheme.caption,
          ),
          SizedBox(height: AppSpacingSemantics.gapStack),
          AppButton(
            label: l10n.confirmDestinationCta,
            onPressed: canConfirm ? onConfirmDestination : null,
            isFullWidth: true,
          ),
          SizedBox(height: AppSpacingSemantics.gapInline),
          AppButton(
            label: l10n.backAction,
            onPressed: canConfirm ? onBack : null,
            isFullWidth: true,
            variant: AppButtonVariant.secondary,
          ),
        ],
      ),
    );
  }
}
