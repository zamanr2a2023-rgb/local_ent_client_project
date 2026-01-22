import 'dart:developer';

import 'package:flutter/material.dart';

import '../../../../app/home/models/sheet_model.dart';
import '../../../../app/home/models/ui_event.dart';
import '../../../../app/l10n/app_localizations_ext.dart';
import '../../../../app/theme/semantic/app_spacing_semantics.dart';
import '../../../../app/widgets/app_button.dart';
import '../../../../app/widgets/app_list_tile.dart';
import '../../../../app/widgets/app_state_view.dart';
import '../../../../app/widgets/app_search_field.dart';
import '../../../../app/widgets/app_text_field.dart';
import '../../../../app/home/controller/trip_ui_state.dart';
import '../../../location/domain/entities/saved_location.dart';
import '../models/sheet_body_kind.dart';
import '../models/sheet_suggestion.dart';
import 'sheets/receipt_sheet.dart';
import 'sheets/requesting_trip_sheet.dart';
import 'sheets/trip_preview_sheet.dart';
import 'sheets/trip_tracking_sheet.dart';

class SheetBodyFields {
  const SheetBodyFields({
    this.pickupQuery = '',
    this.destinationQuery = '',
    this.pickupSuggestions = const [],
    this.destinationSuggestions = const [],
    this.recentLocations = const [],
    this.favoriteLocations = const [],
    this.isPickupSuggestionsLoading = false,
    this.isDestinationSuggestionsLoading = false,
    this.isPickupLabelResolving = false,
    this.isDestinationLabelResolving = false,
    this.isPickupLocating = false,
    this.isPickupLocationFailed = false,
    this.locationPermissionMessage,
    this.showLocationPermissionAction = false,
    this.locationPermissionOpensSettings = false,
    this.isDestinationSearchOffline = false,
    this.isRequesting = false,
    this.isCancelling = false,
    this.tripTrackingData,
    this.tripPreviewData,
  });

  final String pickupQuery;
  final String destinationQuery;
  final List<SheetSuggestion> pickupSuggestions;
  final List<SheetSuggestion> destinationSuggestions;
  final List<SavedLocation> recentLocations;
  final List<SavedLocation> favoriteLocations;
  final bool isPickupSuggestionsLoading;
  final bool isDestinationSuggestionsLoading;
  final bool isPickupLabelResolving;
  final bool isDestinationLabelResolving;
  final bool isPickupLocating;
  final bool isPickupLocationFailed;
  final String? locationPermissionMessage;
  final bool showLocationPermissionAction;
  final bool locationPermissionOpensSettings;
  final bool isDestinationSearchOffline;
  final bool isRequesting;
  final bool isCancelling;
  final TripTrackingSheetData? tripTrackingData;
  final TripPreviewSheetData? tripPreviewData;
}

class SheetBodyBuilder {
  const SheetBodyBuilder();

  Widget build({
    required BuildContext context,
    required SheetBodyKind kind,
    required TripUiState tripUiState,
    required SheetPresentation presentation,
    required SheetBodyFields fields,
    required ValueChanged<UiEvent> onEvent,
    VoidCallback? onSearchFocus,
    VoidCallback? onCompactSearchTap,
    VoidCallback? onExpandToFull,
  }) {
    switch (kind) {
      case SheetBodyKind.idlePrompt:
        return _IdlePromptBody(
          presentation: presentation,
          title: context.l10n.destinationPromptPlaceholder,
          label: context.l10n.destinationPromptPlaceholder,
          query: fields.destinationQuery,
          hintText: fields.destinationQuery.isEmpty
              ? context.l10n.destinationPromptPlaceholder
              : fields.destinationQuery,
          suggestions: fields.destinationSuggestions,
          isSuggestionsLoading: fields.isDestinationSuggestionsLoading,
          recentLocations: fields.recentLocations,
          favoriteLocations: fields.favoriteLocations,
          locationPermissionMessage: fields.locationPermissionMessage,
          showLocationPermissionAction: fields.showLocationPermissionAction,
          locationPermissionOpensSettings: fields.locationPermissionOpensSettings,
          isSearchOffline: fields.isDestinationSearchOffline,
          onSuggestionSelected: onEvent,
          onRecentSelected: (location) => onEvent(
            SheetActionTriggered(
              actionId: 'select-recent-destination',
              metadata: {
                'locationId': location.id,
                'latitude': location.point.latitude,
                'longitude': location.point.longitude,
                'label': location.label,
              },
            ),
          ),
          onFavoriteSelected: (location) => onEvent(
            SheetActionTriggered(
              actionId: 'select-favorite-destination',
              metadata: {
                'locationId': location.id,
                'latitude': location.point.latitude,
                'longitude': location.point.longitude,
                'label': location.label,
              },
            ),
          ),
          onChanged: (query) => onEvent(
            SheetActionTriggered(
              actionId: 'destination-query-changed',
              metadata: {'query': query},
            ),
          ),
          onRetrySearch: () => onEvent(
            const SheetActionTriggered(actionId: 'retry-destination-search'),
          ),
          onLocationPermissionAction: () => onEvent(
            SheetActionTriggered(
              actionId: 'enable-location-permission',
              metadata: {'openSettings': fields.locationPermissionOpensSettings},
            ),
          ),
          onFocus: onSearchFocus,
          onCompactSearchTap: onCompactSearchTap,
        );
      case SheetBodyKind.pickupSelection:
        final hasPickup = tripUiState.pickupPoint != null;
        final isPickupLocating = fields.isPickupLocating;
        final pickupStatusText =
            isPickupLocating
                ? context.l10n.pickupLocationStatusLocating
                : fields.isPickupLocationFailed
                ? context.l10n.pickupLocationStatusFailed
                : null;
        final destinationSummary =
            tripUiState.destinationLabel.isNotEmpty
                ? tripUiState.destinationLabel
                : fields.destinationQuery;
        return _LocationSelectionBody(
          presentation: presentation,
          label: context.l10n.pickupLabel,
          hintText: fields.pickupQuery.isEmpty
              ? context.l10n.pickupInputHint
              : fields.pickupQuery,
          inputHelperText: isPickupLocating
              ? context.l10n.clientHomeLocatingPickupLabel
              : fields.isPickupLabelResolving
              ? context.l10n.clientHomeUpdatingLocationLabel
              : null,
          mapHintText: context.l10n.clientHomeDragMapHint,
          confirmLabel: context.l10n.confirmPickupCta,
          secondaryLabel: context.l10n.cancelAction,
          icon: Icons.my_location_outlined,
          isConfirmEnabled: hasPickup,
          isLabelResolving:
              fields.isPickupLabelResolving || fields.isPickupLocating,
          showUseCurrentLocation: true,
          onUseCurrentLocation: () => onEvent(
            const SheetActionTriggered(actionId: 'use-current-location'),
          ),
          statusText: pickupStatusText,
          onConfirm: () =>
              onEvent(const PrimaryCtaTriggered(ctaId: 'confirm-pickup')),
          onSecondary: () =>
              onEvent(const SheetActionTriggered(actionId: 'cancel-pickup')),
          summaryTitle: destinationSummary.isNotEmpty
              ? context.l10n.destinationInputLabel
              : null,
          summaryValue: destinationSummary.isNotEmpty ? destinationSummary : null,
          summaryActionLabel:
              destinationSummary.isNotEmpty
                  ? context.l10n.editDestinationAction
                  : null,
          onSummaryAction:
              destinationSummary.isNotEmpty
                  ? () => onEvent(
                        const SheetActionTriggered(actionId: 'edit-destination'),
                      )
                  : null,
          compactSummaryValue: fields.pickupQuery,
          compactSummaryIcon: Icons.my_location_outlined,
          compactSummaryActionLabel: context.l10n.editPickupAction,
          suggestions: fields.pickupSuggestions,
          isSuggestionsLoading: fields.isPickupSuggestionsLoading,
          recentLocations: fields.recentLocations,
          favoriteLocations: fields.favoriteLocations,
          onSuggestionSelected: onEvent,
          onRecentSelected: (location) => onEvent(
            SheetActionTriggered(
              actionId: 'select-recent-pickup',
              metadata: {
                'locationId': location.id,
                'latitude': location.point.latitude,
                'longitude': location.point.longitude,
                'label': location.label,
              },
            ),
          ),
          onFavoriteSelected: (location) => onEvent(
            SheetActionTriggered(
              actionId: 'select-favorite-pickup',
              metadata: {
                'locationId': location.id,
                'latitude': location.point.latitude,
                'longitude': location.point.longitude,
                'label': location.label,
              },
            ),
          ),
          textInputAction: TextInputAction.next,
          onFocus: onSearchFocus,
          onChanged: (query) => onEvent(
            SheetActionTriggered(
              actionId: 'pickup-query-changed',
              metadata: {'query': query},
            ),
          ),
        );
      case SheetBodyKind.destinationSelection:
        final hasDestination = tripUiState.destinationPoint != null;
        final isHalfPresentation = presentation == SheetPresentation.half;
        final pickupSummary = tripUiState.pickupLabel.isNotEmpty
            ? tripUiState.pickupLabel
            : fields.pickupQuery;
        final destinationSummary = tripUiState.destinationLabel.isNotEmpty
            ? tripUiState.destinationLabel
            : fields.destinationQuery;
        final destinationInputValue = fields.destinationQuery.isNotEmpty
            ? fields.destinationQuery
            : tripUiState.destinationLabel;
        final showPickupSummary =
            presentation == SheetPresentation.full && pickupSummary.isNotEmpty;
        final showDestinationSummary = isHalfPresentation;
        final resolvedDestinationSummary = destinationSummary.isNotEmpty
            ? destinationSummary
            : context.l10n.destinationInputHint;
        final summaryTitle = showDestinationSummary
            ? context.l10n.destinationInputLabel
            : showPickupSummary
                ? context.l10n.pickupLabel
                : null;
        final summaryValue = showDestinationSummary
            ? resolvedDestinationSummary
            : showPickupSummary
                ? pickupSummary
                : null;
        final summaryActionLabel =
            (showDestinationSummary || showPickupSummary)
                ? context.l10n.editAction
                : null;
        final summaryActionEvent =
            showPickupSummary
                ? () => onEvent(
                      const SheetActionTriggered(actionId: 'edit-pickup'),
                    )
                : null;
        return _LocationSelectionBody(
          presentation: presentation,
          label: context.l10n.destinationInputLabel,
          hintText: context.l10n.destinationInputHint,
          inputValue: destinationInputValue,
          inputHelperText: fields.isDestinationLabelResolving
              ? context.l10n.clientHomeUpdatingLocationLabel
              : context.l10n.destinationInputHelper,
          mapHintText: context.l10n.clientHomeDragMapHint,
          confirmLabel: context.l10n.confirmDestinationCta,
          secondaryLabel: context.l10n.backAction,
          icon: Icons.place_outlined,
          isConfirmEnabled: hasDestination,
          isLabelResolving: fields.isDestinationLabelResolving,
          onConfirm: () =>
              onEvent(const PrimaryCtaTriggered(ctaId: 'confirm-destination')),
          onSecondary: () =>
              onEvent(const SheetActionTriggered(actionId: 'back-to-pickup')),
          summaryTitle: summaryTitle,
          summaryValue: summaryValue,
          summaryActionLabel: summaryActionLabel,
          onSummaryAction: summaryActionEvent,
          focusOnSummaryAction: isHalfPresentation,
          hideInputInHalf: true,
          suggestions: fields.destinationSuggestions,
          isSuggestionsLoading: fields.isDestinationSuggestionsLoading,
          recentLocations: fields.recentLocations,
          favoriteLocations: fields.favoriteLocations,
          onSuggestionSelected: onEvent,
          onRecentSelected: (location) => onEvent(
            SheetActionTriggered(
              actionId: 'select-recent-destination',
              metadata: {
                'locationId': location.id,
                'latitude': location.point.latitude,
                'longitude': location.point.longitude,
                'label': location.label,
              },
            ),
          ),
          onFavoriteSelected: (location) => onEvent(
            SheetActionTriggered(
              actionId: 'select-favorite-destination',
              metadata: {
                'locationId': location.id,
                'latitude': location.point.latitude,
                'longitude': location.point.longitude,
                'label': location.label,
              },
            ),
          ),
          textInputAction: TextInputAction.done,
          onFocus: onSearchFocus,
          onChanged: (query) => onEvent(
            SheetActionTriggered(
              actionId: 'destination-query-changed',
              metadata: {'query': query},
            ),
          ),
        );
      case SheetBodyKind.tripPreview:
        return TripPreviewSheet(
          tripUiState: tripUiState,
          data: fields.tripPreviewData,
          presentation: presentation,
          onRequestTrip: () =>
              onEvent(const PrimaryCtaTriggered(ctaId: 'request-ride')),
          onEditPickup: () => onEvent(
            const SheetActionTriggered(actionId: 'edit-pickup'),
          ),
          onEditDestination: () => onEvent(
            const SheetActionTriggered(actionId: 'edit-destination'),
          ),
          onBack: () => onEvent(
            const SheetActionTriggered(actionId: 'back-to-destination'),
          ),
          onExpandToFull: onExpandToFull ?? () {},
          isRequesting: fields.isRequesting,
        );
      case SheetBodyKind.requestingTrip:
        return RequestingTripSheet(
          tripUiState: tripUiState,
          onCancelRequest: () => onEvent(const CancelRequestPressed()),
          onRetry: () => onEvent(_requestingResetEvent(tripUiState)),
          onBackToHome: () => onEvent(
            const SheetActionTriggered(actionId: 'back-to-home'),
          ),
          onRequestAgain: () => onEvent(
            const SheetActionTriggered(actionId: 'request-again'),
          ),
          onClose: () => onEvent(
            const SheetActionTriggered(actionId: 'close-request'),
          ),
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
        return TripTrackingSheet(data: tripTrackingData, onEvent: onEvent);
      case SheetBodyKind.receipt:
        final tripTrackingData = fields.tripTrackingData;
        if (tripTrackingData == null) {
          return AppStateView(
            variant: AppStateViewVariant.empty,
            title: context.l10n.tripReceiptTitle,
            message: context.l10n.tripDataUnavailableMessage,
          );
        }
        return ReceiptSheet(
          data: tripTrackingData,
          onDone: () =>
              onEvent(const PrimaryCtaTriggered(ctaId: 'receipt-done')),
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
  const _IdlePromptBody({
    required this.presentation,
    required this.title,
    required this.label,
    required this.query,
    required this.hintText,
    required this.suggestions,
    required this.isSuggestionsLoading,
    required this.recentLocations,
    required this.favoriteLocations,
    this.locationPermissionMessage,
    this.showLocationPermissionAction = false,
    this.locationPermissionOpensSettings = false,
    this.isSearchOffline = false,
    required this.onSuggestionSelected,
    required this.onRecentSelected,
    required this.onFavoriteSelected,
    required this.onChanged,
    this.onRetrySearch,
    this.onLocationPermissionAction,
    this.onFocus,
    this.onCompactSearchTap,
  });

  final SheetPresentation presentation;
  final String title;
  final String label;
  final String query;
  final String hintText;
  final List<SheetSuggestion> suggestions;
  final bool isSuggestionsLoading;
  final List<SavedLocation> recentLocations;
  final List<SavedLocation> favoriteLocations;
  final String? locationPermissionMessage;
  final bool showLocationPermissionAction;
  final bool locationPermissionOpensSettings;
  final bool isSearchOffline;
  final ValueChanged<UiEvent> onSuggestionSelected;
  final ValueChanged<SavedLocation> onRecentSelected;
  final ValueChanged<SavedLocation> onFavoriteSelected;
  final ValueChanged<String> onChanged;
  final VoidCallback? onRetrySearch;
  final VoidCallback? onLocationPermissionAction;
  final VoidCallback? onFocus;
  final VoidCallback? onCompactSearchTap;

  @override
  Widget build(BuildContext context) {
    if (presentation == SheetPresentation.peek) {
      return _IdleCompactSearchAffordance(onTap: onCompactSearchTap);
    }
    return _IdleSearchBody(
      presentation: presentation,
      title: title,
      label: label,
      query: query,
      hintText: hintText,
      suggestions: suggestions,
      isSuggestionsLoading: isSuggestionsLoading,
      recentLocations: recentLocations,
      favoriteLocations: favoriteLocations,
      locationPermissionMessage: locationPermissionMessage,
      showLocationPermissionAction: showLocationPermissionAction,
      isSearchOffline: isSearchOffline,
      onSuggestionSelected: onSuggestionSelected,
      onRecentSelected: onRecentSelected,
      onFavoriteSelected: onFavoriteSelected,
      onChanged: onChanged,
      onRetrySearch: onRetrySearch,
      onLocationPermissionAction: onLocationPermissionAction,
      onFocus: onFocus,
    );
  }
}

class _IdleSearchBody extends StatefulWidget {
  const _IdleSearchBody({
    required this.presentation,
    required this.title,
    required this.label,
    required this.query,
    required this.hintText,
    required this.suggestions,
    required this.isSuggestionsLoading,
    required this.recentLocations,
    required this.favoriteLocations,
    this.locationPermissionMessage,
    this.showLocationPermissionAction = false,
    this.isSearchOffline = false,
    required this.onSuggestionSelected,
    required this.onRecentSelected,
    required this.onFavoriteSelected,
    required this.onChanged,
    this.onRetrySearch,
    this.onLocationPermissionAction,
    this.onFocus,
  });

  final SheetPresentation presentation;
  final String title;
  final String label;
  final String query;
  final String hintText;
  final List<SheetSuggestion> suggestions;
  final bool isSuggestionsLoading;
  final List<SavedLocation> recentLocations;
  final List<SavedLocation> favoriteLocations;
  final String? locationPermissionMessage;
  final bool showLocationPermissionAction;
  final bool isSearchOffline;
  final ValueChanged<UiEvent> onSuggestionSelected;
  final ValueChanged<SavedLocation> onRecentSelected;
  final ValueChanged<SavedLocation> onFavoriteSelected;
  final ValueChanged<String> onChanged;
  final VoidCallback? onRetrySearch;
  final VoidCallback? onLocationPermissionAction;
  final VoidCallback? onFocus;

  @override
  State<_IdleSearchBody> createState() => _IdleSearchBodyState();
}

class _IdleSearchBodyState extends State<_IdleSearchBody> {
  late final FocusNode _focusNode;
  late final TextEditingController _destinationController;
  bool _hasFocus = false;
  bool _hasDestinationText = false;
  bool _hasRequestedFocusForFull = false;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode();
    _destinationController = TextEditingController(text: widget.query);
    _focusNode.addListener(_handleFocusChange);
    _destinationController.addListener(_handleDestinationTextChange);
    _hasDestinationText = _destinationController.text.isNotEmpty;
  }

  @override
  void dispose() {
    _focusNode.removeListener(_handleFocusChange);
    _focusNode.dispose();
    _destinationController.removeListener(_handleDestinationTextChange);
    _destinationController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant _IdleSearchBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.query != _destinationController.text) {
      _destinationController.value = _destinationController.value.copyWith(
        text: widget.query,
        selection: TextSelection.collapsed(offset: widget.query.length),
        composing: TextRange.empty,
      );
    }
    if (widget.presentation != oldWidget.presentation) {
      log(
        'SheetBody: idle search presentation updated to ${widget.presentation}.',
        name: 'SheetBody',
      );
      if (widget.presentation == SheetPresentation.full &&
          oldWidget.presentation != SheetPresentation.full) {
        _requestDestinationFocusForFull();
      } else if (widget.presentation != SheetPresentation.full) {
        _hasRequestedFocusForFull = false;
      }
    }
  }

  void _requestDestinationFocusForFull() {
    if (_hasRequestedFocusForFull || _focusNode.hasFocus) {
      return;
    }
    _hasRequestedFocusForFull = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || widget.presentation != SheetPresentation.full) {
        _hasRequestedFocusForFull = false;
        return;
      }
      log('SheetBody: requesting destination focus for full presentation.',
          name: 'SheetBody');
      _focusNode.requestFocus();
    });
  }

  void _handleFocusChange() {
    if (_hasFocus != _focusNode.hasFocus) {
      setState(() {
        _hasFocus = _focusNode.hasFocus;
      });
    }
    if (_focusNode.hasFocus && widget.onFocus != null) {
      log('SheetBody: destination search focused.', name: 'SheetBody');
      widget.onFocus!();
    }
  }

  void _handleDestinationTextChange() {
    final hasText = _destinationController.text.isNotEmpty;
    if (_hasDestinationText != hasText) {
      setState(() {
        _hasDestinationText = hasText;
      });
    }
  }

  void _handleClearDestination() {
    log('SheetBody: destination search cleared.', name: 'SheetBody');
    _destinationController.clear();
    widget.onChanged('');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final trimmedQuery = widget.query.trim();
    final hasQuery = trimmedQuery.isNotEmpty;
    final showAutosuggest = widget.presentation == SheetPresentation.full;
    final showQuickLists = widget.presentation == SheetPresentation.half;
    final hasQuickLists =
        showQuickLists &&
        (widget.recentLocations.isNotEmpty ||
            widget.favoriteLocations.isNotEmpty);
    final showStartTypingHint =
        showAutosuggest &&
        _hasFocus &&
        widget.query.isEmpty &&
        widget.suggestions.isEmpty &&
        !widget.isSuggestionsLoading;
    final showOfflineState =
        showAutosuggest &&
        hasQuery &&
        widget.isSearchOffline &&
        widget.presentation != SheetPresentation.peek;
    final showNoResultsState =
        showAutosuggest &&
        hasQuery &&
        !widget.isSearchOffline &&
        !widget.isSuggestionsLoading &&
        widget.suggestions.isEmpty;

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
          Text(widget.title, style: theme.textTheme.titleLarge),
          SizedBox(height: AppSpacingSemantics.gapCompact),
          AppSearchField(
            controller: _destinationController,
            focusNode: _focusNode,
            labelText: widget.label,
            hintText: widget.hintText,
            suffixIcon: _hasDestinationText
                ? Semantics(
                    label: context.l10n.clearDestinationLabel,
                    button: true,
                    child: IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: _handleClearDestination,
                    ),
                  )
                : null,
            textInputAction: TextInputAction.search,
            onChanged: widget.onChanged,
            enableInteractiveSelection: false,
          ),
          if (showOfflineState) ...[
            SizedBox(height: AppSpacingSemantics.gapInline),
            Text(
              context.l10n.searchOfflineMessage,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (!hasQuickLists && widget.onRetrySearch != null) ...[
              SizedBox(height: AppSpacingSemantics.gapInline),
              AppButton(
                label: context.l10n.retryAction,
                onPressed: widget.onRetrySearch,
                variant: AppButtonVariant.secondary,
                size: AppButtonSize.sm,
              ),
            ],
          ],
          if (showStartTypingHint) ...[
            SizedBox(height: AppSpacingSemantics.gapInline),
            Text(
              context.l10n.clientHomeStartTypingMessage,
              style: theme.textTheme.bodySmall,
            ),
          ],
          if (showNoResultsState) ...[
            SizedBox(height: AppSpacingSemantics.gapInline),
            Text(
              context.l10n.searchNoResultsTitle,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            SizedBox(height: AppSpacingSemantics.gapInline),
            Text(
              context.l10n.searchNoResultsHint,
              style: theme.textTheme.bodySmall,
            ),
          ],
          if (showAutosuggest && widget.isSuggestionsLoading) ...[
            SizedBox(height: AppSpacingSemantics.gapInline),
            const LinearProgressIndicator(),
          ],
          if (showAutosuggest && widget.suggestions.isNotEmpty) ...[
            SizedBox(height: AppSpacingSemantics.gapInline),
            ...widget.suggestions.map(
              (suggestion) => AppListTile(
                title: suggestion.title,
                subtitle: suggestion.subtitle,
                leading: suggestion.icon == null ? null : Icon(suggestion.icon),
                onTap: () => widget.onSuggestionSelected(suggestion.event),
                size: AppListTileSize.compact,
              ),
            ),
          ],
          if (showQuickLists && widget.recentLocations.isNotEmpty) ...[
            SizedBox(height: AppSpacingSemantics.gapStack),
            Text(
              context.l10n.clientHomeRecentDestinationsTitle,
              style: theme.textTheme.titleSmall,
            ),
            SizedBox(height: AppSpacingSemantics.gapInline),
            ...widget.recentLocations.map(
              (location) => AppListTile(
                title: location.label,
                subtitle: location.address,
                leading: const Icon(Icons.access_time),
                onTap: () => widget.onRecentSelected(location),
                size: AppListTileSize.compact,
              ),
            ),
          ],
          if (showQuickLists && widget.favoriteLocations.isNotEmpty) ...[
            SizedBox(height: AppSpacingSemantics.gapStack),
            Text(
              context.l10n.clientHomeFavoriteLocationsTitle,
              style: theme.textTheme.titleSmall,
            ),
            SizedBox(height: AppSpacingSemantics.gapInline),
            ...widget.favoriteLocations.map(
              (location) => AppListTile(
                title: location.label,
                subtitle: location.address,
                leading: const Icon(Icons.star),
                onTap: () => widget.onFavoriteSelected(location),
                size: AppListTileSize.compact,
              ),
            ),
          ],
          if (widget.locationPermissionMessage != null) ...[
            SizedBox(height: AppSpacingSemantics.gapStack),
            Text(
              widget.locationPermissionMessage!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (widget.showLocationPermissionAction &&
                widget.onLocationPermissionAction != null) ...[
              SizedBox(height: AppSpacingSemantics.gapInline),
              AppButton(
                label: context.l10n.locationEnableHintAction,
                onPressed: widget.onLocationPermissionAction,
                variant: AppButtonVariant.secondary,
                size: AppButtonSize.sm,
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _IdleCompactSearchAffordance extends StatelessWidget {
  const _IdleCompactSearchAffordance({required this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacingSemantics.gapSection,
        0,
        AppSpacingSemantics.gapSection,
        AppSpacingSemantics.gapSection,
      ),
      child: GestureDetector(
        onTap: onTap,
        child: AbsorbPointer(
          child: AppSearchField(
            labelText: context.l10n.destinationPromptPlaceholder,
            hintText: context.l10n.destinationPromptPlaceholder,
            enableInteractiveSelection: false,
          ),
        ),
      ),
    );
  }
}

class _LocationSelectionBody extends StatefulWidget {
  const _LocationSelectionBody({
    required this.presentation,
    required this.label,
    required this.hintText,
    this.inputValue,
    this.inputHelperText,
    this.mapHintText,
    required this.confirmLabel,
    required this.secondaryLabel,
    required this.icon,
    required this.onConfirm,
    required this.onSecondary,
    required this.isConfirmEnabled,
    required this.isLabelResolving,
    this.summaryTitle,
    this.summaryValue,
    this.summaryActionLabel,
    this.onSummaryAction,
    this.focusOnSummaryAction = false,
    this.compactSummaryValue,
    this.compactSummaryIcon,
    this.compactSummaryActionLabel,
    required this.suggestions,
    required this.isSuggestionsLoading,
    required this.onSuggestionSelected,
    this.recentLocations = const [],
    this.favoriteLocations = const [],
    this.onRecentSelected,
    this.onFavoriteSelected,
    required this.textInputAction,
    this.onFocus,
    this.onChanged,
    this.showUseCurrentLocation = false,
    this.onUseCurrentLocation,
    this.statusText,
    this.hideInputInHalf = false,
  });

  final SheetPresentation presentation;
  final String label;
  final String hintText;
  final String? inputValue;
  final String? inputHelperText;
  final String? mapHintText;
  final String confirmLabel;
  final String secondaryLabel;
  final IconData icon;
  final VoidCallback onConfirm;
  final VoidCallback onSecondary;
  final bool isConfirmEnabled;
  final bool isLabelResolving;
  final String? summaryTitle;
  final String? summaryValue;
  final String? summaryActionLabel;
  final VoidCallback? onSummaryAction;
  final bool focusOnSummaryAction;
  final String? compactSummaryValue;
  final IconData? compactSummaryIcon;
  final String? compactSummaryActionLabel;
  final List<SheetSuggestion> suggestions;
  final bool isSuggestionsLoading;
  final ValueChanged<UiEvent> onSuggestionSelected;
  final List<SavedLocation> recentLocations;
  final List<SavedLocation> favoriteLocations;
  final ValueChanged<SavedLocation>? onRecentSelected;
  final ValueChanged<SavedLocation>? onFavoriteSelected;
  final TextInputAction textInputAction;
  final VoidCallback? onFocus;
  final ValueChanged<String>? onChanged;
  final bool showUseCurrentLocation;
  final VoidCallback? onUseCurrentLocation;
  final String? statusText;
  final bool hideInputInHalf;

  @override
  State<_LocationSelectionBody> createState() => _LocationSelectionBodyState();
}

class _LocationSelectionBodyState extends State<_LocationSelectionBody> {
  late final FocusNode _focusNode;
  TextEditingController? _textController;
  bool _hasInputText = false;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode();
    _focusNode.addListener(_handleFocusChange);
    if (widget.inputValue != null) {
      _textController = TextEditingController(text: widget.inputValue);
      _textController?.addListener(_handleInputTextChange);
      _hasInputText = _textController?.text.isNotEmpty ?? false;
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_handleFocusChange);
    _focusNode.dispose();
    _textController?.removeListener(_handleInputTextChange);
    _textController?.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant _LocationSelectionBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_textController != null && widget.inputValue != null) {
      final nextValue = widget.inputValue ?? '';
      if (nextValue != _textController?.text) {
        _textController?.value = _textController!.value.copyWith(
          text: nextValue,
          selection: TextSelection.collapsed(offset: nextValue.length),
          composing: TextRange.empty,
        );
      }
    }
  }

  void _handleFocusChange() {
    if (_focusNode.hasFocus && widget.onFocus != null) {
      log('SheetBody: location search focused.', name: 'SheetBody');
      widget.onFocus!();
    }
    if (_focusNode.hasFocus && _textController != null) {
      final textLength = _textController?.text.length ?? 0;
      _textController?.selection = TextSelection.collapsed(offset: textLength);
    }
  }

  void _handleInputTextChange() {
    final hasText = _textController?.text.isNotEmpty ?? false;
    if (_hasInputText != hasText) {
      setState(() {
        _hasInputText = hasText;
      });
    }
  }

  void _handleClearInput() {
    log('SheetBody: destination input cleared.', name: 'SheetBody');
    _textController?.clear();
    widget.onChanged?.call('');
  }

  void _handleCompactSummaryEdit() {
    log('SheetBody: compact summary edit pressed.', name: 'SheetBody');
    _focusNode.requestFocus();
  }

  void _handleSummaryAction() {
    if (widget.onSummaryAction == null && !widget.focusOnSummaryAction) {
      return;
    }
    log('SheetBody: summary action pressed.', name: 'SheetBody');
    if (widget.focusOnSummaryAction) {
      _focusNode.requestFocus();
    }
    widget.onSummaryAction?.call();
  }

  @override
  Widget build(BuildContext context) {
    final isHalfPresentation = widget.presentation == SheetPresentation.half;
    final shouldHideInput = widget.hideInputInHalf && isHalfPresentation;
    final canShowCompactSummary =
        isHalfPresentation &&
        widget.compactSummaryValue != null &&
        widget.compactSummaryValue!.trim().isNotEmpty;
    final canShowSummaryAction =
        widget.summaryActionLabel != null &&
        (widget.onSummaryAction != null || widget.focusOnSummaryAction);
    final showClearButton =
        _textController != null && _hasInputText && !widget.isLabelResolving;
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
          if (canShowCompactSummary) ...[
            AppListTile(
              title: widget.compactSummaryValue!,
              leading: Icon(widget.compactSummaryIcon ?? widget.icon),
              trailing: AppButton(
                label:
                    widget.compactSummaryActionLabel ??
                    context.l10n.editPickupAction,
                onPressed: _handleCompactSummaryEdit,
                variant: AppButtonVariant.secondary,
                size: AppButtonSize.sm,
              ),
              size: AppListTileSize.compact,
            ),
            SizedBox(height: AppSpacingSemantics.gapStack),
          ],
          if (widget.summaryTitle != null && widget.summaryValue != null) ...[
            AppListTile(
              title: widget.summaryTitle!,
              subtitle: widget.summaryValue!,
              leading: const Icon(Icons.place_outlined),
              trailing:
                  canShowSummaryAction
                      ? AppButton(
                          label: widget.summaryActionLabel!,
                          onPressed: _handleSummaryAction,
                          variant: AppButtonVariant.secondary,
                          size: AppButtonSize.sm,
                        )
                      : null,
              size: AppListTileSize.compact,
            ),
            SizedBox(height: AppSpacingSemantics.gapStack),
          ],
          if (widget.showUseCurrentLocation &&
              widget.onUseCurrentLocation != null) ...[
            AppListTile(
              title: context.l10n.useCurrentLocationLabel,
              leading: const Icon(Icons.gps_fixed),
              onTap: widget.onUseCurrentLocation,
              size: AppListTileSize.regular,
            ),
            SizedBox(height: AppSpacingSemantics.gapStack),
          ],
          Offstage(
            offstage: shouldHideInput,
            child: AppTextField(
              controller: _textController,
              focusNode: _focusNode,
              labelText: widget.label,
              hintText: widget.hintText,
              helperText: widget.inputHelperText,
              prefixIcon: Icon(widget.icon),
              suffixIcon:
                  widget.isLabelResolving
                      ? SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        )
                      : showClearButton
                      ? Semantics(
                          label: context.l10n.clearDestinationLabel,
                          button: true,
                          child: IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: _handleClearInput,
                          ),
                        )
                      : null,
              textInputAction: widget.textInputAction,
              onChanged: widget.onChanged,
            ),
          ),
          if (!shouldHideInput && widget.mapHintText != null) ...[
            SizedBox(height: AppSpacingSemantics.gapInline),
            Text(
              widget.mapHintText!,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
          if (!isHalfPresentation && widget.isSuggestionsLoading) ...[
            SizedBox(height: AppSpacingSemantics.gapInline),
            const LinearProgressIndicator(),
          ],
          if (!isHalfPresentation && widget.suggestions.isNotEmpty) ...[
            SizedBox(height: AppSpacingSemantics.gapInline),
            ...widget.suggestions.map(
              (suggestion) => AppListTile(
                title: suggestion.title,
                subtitle: suggestion.subtitle,
                leading: suggestion.icon == null ? null : Icon(suggestion.icon),
                onTap: () => widget.onSuggestionSelected(suggestion.event),
                size: AppListTileSize.compact,
              ),
            ),
          ],
          if (!isHalfPresentation && widget.recentLocations.isNotEmpty) ...[
            SizedBox(height: AppSpacingSemantics.gapStack),
            Text(
              context.l10n.clientHomeRecentDestinationsTitle,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            SizedBox(height: AppSpacingSemantics.gapInline),
            ...widget.recentLocations.map(
              (location) => AppListTile(
                title: location.label,
                subtitle: location.address,
                leading: const Icon(Icons.access_time),
                onTap: () => widget.onRecentSelected?.call(location),
                size: AppListTileSize.compact,
              ),
            ),
          ],
          if (!isHalfPresentation && widget.favoriteLocations.isNotEmpty) ...[
            SizedBox(height: AppSpacingSemantics.gapStack),
            Text(
              context.l10n.clientHomeFavoriteLocationsTitle,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            SizedBox(height: AppSpacingSemantics.gapInline),
            ...widget.favoriteLocations.map(
              (location) => AppListTile(
                title: location.label,
                subtitle: location.address,
                leading: const Icon(Icons.star),
                onTap: () => widget.onFavoriteSelected?.call(location),
                size: AppListTileSize.compact,
              ),
            ),
          ],
          SizedBox(height: AppSpacingSemantics.gapStack),
          AppButton(
            label: widget.confirmLabel,
            onPressed: widget.isConfirmEnabled ? widget.onConfirm : null,
            isFullWidth: true,
          ),
          SizedBox(height: AppSpacingSemantics.gapInline),
          AppButton(
            label: widget.secondaryLabel,
            onPressed: widget.onSecondary,
            isFullWidth: true,
            variant: AppButtonVariant.secondary,
          ),
          if (widget.statusText != null) ...[
            SizedBox(height: AppSpacingSemantics.gapInline),
            Text(
              widget.statusText!,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ],
      ),
    );
  }
}
