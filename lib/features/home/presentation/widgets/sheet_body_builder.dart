import 'package:flutter/material.dart';

import '../../../../app/home/models/ui_event.dart';
import '../../../../app/l10n/app_localizations_ext.dart';
import '../../../../app/theme/semantic/app_spacing_semantics.dart';
import '../../../../app/widgets/app_button.dart';
import '../../../../app/widgets/app_list_tile.dart';
import '../../../../app/widgets/app_state_view.dart';
import '../../../../app/widgets/app_text_field.dart';
import '../../../../app/home/controller/trip_ui_state.dart';
import '../models/sheet_body_kind.dart';
import '../models/sheet_suggestion.dart';
import 'sheets/requesting_trip_sheet.dart';
import 'sheets/trip_preview_sheet.dart';
import 'sheets/trip_tracking_sheet.dart';

class SheetBodyFields {
  const SheetBodyFields({
    this.pickupQuery = '',
    this.destinationQuery = '',
    this.pickupSuggestions = const [],
    this.destinationSuggestions = const [],
    this.isPickupSuggestionsLoading = false,
    this.isDestinationSuggestionsLoading = false,
    this.isRequesting = false,
    this.isCancelling = false,
    this.tripTrackingData,
  });

  final String pickupQuery;
  final String destinationQuery;
  final List<SheetSuggestion> pickupSuggestions;
  final List<SheetSuggestion> destinationSuggestions;
  final bool isPickupSuggestionsLoading;
  final bool isDestinationSuggestionsLoading;
  final bool isRequesting;
  final bool isCancelling;
  final TripTrackingSheetData? tripTrackingData;
}

class SheetBodyBuilder {
  const SheetBodyBuilder();

  Widget build({
    required BuildContext context,
    required SheetBodyKind kind,
    required TripUiState tripUiState,
    required SheetBodyFields fields,
    required ValueChanged<UiEvent> onEvent,
  }) {
    switch (kind) {
      case SheetBodyKind.idlePrompt:
        return _IdlePromptBody(onEvent: onEvent);
      case SheetBodyKind.pickupSelection:
        return _LocationSelectionBody(
          label: context.l10n.pickupLabel,
          hintText: fields.pickupQuery.isEmpty
              ? context.l10n.pickupInputHint
              : fields.pickupQuery,
          mapHintText: context.l10n.clientHomeDragMapHint,
          confirmLabel: context.l10n.confirmPickupCta,
          secondaryLabel: context.l10n.cancelAction,
          icon: Icons.my_location_outlined,
          isConfirmEnabled:
              tripUiState is PickupSelectionState || tripUiState is NoActiveTrip,
          onConfirm: () => onEvent(
            const PrimaryCtaTriggered(ctaId: 'confirm-pickup'),
          ),
          onSecondary: () => onEvent(
            const SheetActionTriggered(actionId: 'cancel-pickup'),
          ),
          suggestions: fields.pickupSuggestions,
          isSuggestionsLoading: fields.isPickupSuggestionsLoading,
          onSuggestionSelected: onEvent,
          textInputAction: TextInputAction.next,
        );
      case SheetBodyKind.destinationSelection:
        return _LocationSelectionBody(
          label: context.l10n.destinationInputLabel,
          hintText: fields.destinationQuery.isEmpty
              ? context.l10n.destinationInputHint
              : fields.destinationQuery,
          inputHelperText: context.l10n.destinationInputHelper,
          mapHintText: context.l10n.clientHomeDragMapHint,
          confirmLabel: context.l10n.confirmDestinationCta,
          secondaryLabel: context.l10n.backAction,
          icon: Icons.place_outlined,
          isConfirmEnabled: tripUiState is DestinationSelectionState,
          onConfirm: () => onEvent(
            const PrimaryCtaTriggered(ctaId: 'confirm-destination'),
          ),
          onSecondary: () => onEvent(
            const SheetActionTriggered(actionId: 'back-to-pickup'),
          ),
          suggestions: fields.destinationSuggestions,
          isSuggestionsLoading: fields.isDestinationSuggestionsLoading,
          onSuggestionSelected: onEvent,
          textInputAction: TextInputAction.done,
        );
      case SheetBodyKind.tripPreview:
        return TripPreviewSheet(
          tripUiState: tripUiState,
          pickupValue: fields.pickupQuery,
          destinationValue: fields.destinationQuery,
          onRequestTrip: () => onEvent(
            const PrimaryCtaTriggered(ctaId: 'request-ride'),
          ),
          onBack: () => onEvent(
            const SheetActionTriggered(actionId: 'back-to-destination'),
          ),
          isRequesting: fields.isRequesting,
        );
      case SheetBodyKind.requestingTrip:
        return RequestingTripSheet(
          tripUiState: tripUiState,
          onCancelRequest: () => onEvent(
            const SheetActionTriggered(actionId: 'cancel-request'),
          ),
          onReset: () => onEvent(_requestingResetEvent(tripUiState)),
          isCancelling: fields.isCancelling,
        );
      case SheetBodyKind.activeTrip:
        final tripTrackingData = fields.tripTrackingData;
        if (tripTrackingData == null) {
          return AppStateView(
            variant: AppStateViewVariant.empty,
            title: context.l10n.tripTrackingTitle,
            message: context.l10n.tripDataUnavailableMessage,
          );
        }
        return TripTrackingSheet(
          data: tripTrackingData,
          onEvent: onEvent,
        );
    }
  }
}

UiEvent _requestingResetEvent(TripUiState tripUiState) {
  if (tripUiState is MatchFailedState || tripUiState is RecoveryRequiredState) {
    return const PrimaryCtaTriggered(ctaId: 'retry-request');
  }
  return const PrimaryCtaTriggered(ctaId: 'reset-request');
}

class _IdlePromptBody extends StatelessWidget {
  const _IdlePromptBody({required this.onEvent});

  final ValueChanged<UiEvent> onEvent;

  @override
  Widget build(BuildContext context) {
    return AppStateView(
      variant: AppStateViewVariant.empty,
      title: context.l10n.selectPickupTitle,
      message: context.l10n.selectPickupDescription,
      action: AppButton(
        label: context.l10n.confirmPickupCta,
        onPressed: () => onEvent(
          const PrimaryCtaTriggered(ctaId: 'confirm-pickup'),
        ),
        isFullWidth: true,
      ),
    );
  }
}

class _LocationSelectionBody extends StatelessWidget {
  const _LocationSelectionBody({
    required this.label,
    required this.hintText,
    this.inputHelperText,
    this.mapHintText,
    required this.confirmLabel,
    required this.secondaryLabel,
    required this.icon,
    required this.onConfirm,
    required this.onSecondary,
    required this.isConfirmEnabled,
    required this.suggestions,
    required this.isSuggestionsLoading,
    required this.onSuggestionSelected,
    required this.textInputAction,
  });

  final String label;
  final String hintText;
  final String? inputHelperText;
  final String? mapHintText;
  final String confirmLabel;
  final String secondaryLabel;
  final IconData icon;
  final VoidCallback onConfirm;
  final VoidCallback onSecondary;
  final bool isConfirmEnabled;
  final List<SheetSuggestion> suggestions;
  final bool isSuggestionsLoading;
  final ValueChanged<UiEvent> onSuggestionSelected;
  final TextInputAction textInputAction;

  @override
  Widget build(BuildContext context) {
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
          AppTextField(
            labelText: label,
            hintText: hintText,
            helperText: inputHelperText,
            prefixIcon: Icon(icon),
            textInputAction: textInputAction,
          ),
          if (mapHintText != null) ...[
            SizedBox(height: AppSpacingSemantics.gapInline),
            Text(
              mapHintText!,
              style: Theme.of(context).textTheme.caption,
            ),
          ],
          if (isSuggestionsLoading) ...[
            SizedBox(height: AppSpacingSemantics.gapInline),
            const LinearProgressIndicator(),
          ],
          if (suggestions.isNotEmpty) ...[
            SizedBox(height: AppSpacingSemantics.gapInline),
            ...suggestions.map(
              (suggestion) => AppListTile(
                title: suggestion.title,
                subtitle: suggestion.subtitle,
                leading:
                    suggestion.icon == null ? null : Icon(suggestion.icon),
                onTap: () => onSuggestionSelected(suggestion.event),
                size: AppListTileSize.compact,
              ),
            ),
          ],
          SizedBox(height: AppSpacingSemantics.gapStack),
          AppButton(
            label: confirmLabel,
            onPressed: isConfirmEnabled ? onConfirm : null,
            isFullWidth: true,
          ),
          SizedBox(height: AppSpacingSemantics.gapInline),
          AppButton(
            label: secondaryLabel,
            onPressed: isConfirmEnabled ? onSecondary : null,
            isFullWidth: true,
            variant: AppButtonVariant.secondary,
          ),
        ],
      ),
    );
  }
}
