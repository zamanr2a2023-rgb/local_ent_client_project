import 'dart:async';
import 'dart:developer';

import '../../../trips/domain/entities/trip.dart';

import 'package:flutter/material.dart';

import '../../../../app/home/controller/home_trip_controller.dart';
import '../../../../app/home/controller/trip_ui_state.dart';
import '../../../../app/home/models/ui_event.dart' as ui_event;
import '../../../../app/home/widgets/cancel_confirm_sheet.dart';
import '../../../home/domain/entities/trip_preview.dart';
import '../../../location/domain/usecases/open_location_permission_settings.dart';
import '../../../location/domain/usecases/request_location_permission.dart';
import '../../../trips/domain/entities/geo_point.dart';
import '../bloc/home_search_cubit.dart';
import '../bloc/trip_ui_cubit.dart';

class HomeUiEventController {
  HomeUiEventController({
    required TripUiCubit tripUiCubit,
    required CancellationPolicyService cancellationPolicyService,
    required String clientId,
    required HomeSearchCubit searchCubit,
    required RequestLocationPermissionUseCase requestLocationPermissionUseCase,
    required OpenLocationPermissionSettingsUseCase
        openLocationPermissionSettingsUseCase,
  }) : _tripUiCubit = tripUiCubit,
       _cancellationPolicyService = cancellationPolicyService,
       _clientId = clientId,
       _searchCubit = searchCubit,
       _requestLocationPermissionUseCase = requestLocationPermissionUseCase,
       _openLocationPermissionSettingsUseCase =
           openLocationPermissionSettingsUseCase;

  final TripUiCubit _tripUiCubit;
  final CancellationPolicyService _cancellationPolicyService;
  final String _clientId;
  final HomeSearchCubit _searchCubit;
  final RequestLocationPermissionUseCase _requestLocationPermissionUseCase;
  final OpenLocationPermissionSettingsUseCase
      _openLocationPermissionSettingsUseCase;

  void handleExitToHome() {
    log(
      'HomeUiEventController: exit to home requested.',
      name: 'HomeUiEventController',
    );
    _searchCubit.resetSearch();
    unawaited(_tripUiCubit.resetRequest());
  }

  Future<void> handle(BuildContext context, ui_event.UiEvent event) async {
    log(
      'HomeUiEventController: handling event ${event.runtimeType}.',
      name: 'HomeUiEventController',
    );
    switch (event) {
      case ui_event.PrimaryCtaTriggered(:final ctaId):
        _handlePrimaryCta(context, ctaId);
      case ui_event.SheetActionTriggered(:final actionId, :final metadata):
        if (metadata != null &&
            (actionId == 'select-recent-pickup' ||
                actionId == 'select-recent-destination' ||
                actionId == 'select-favorite-pickup' ||
                actionId == 'select-favorite-destination')) {
          _handleSavedLocationSelection(
            context,
            metadata,
            isPickup: actionId.contains('pickup'),
          );
        } else {
          await _handleSheetAction(context, actionId, metadata);
        }
      case ui_event.CancelRequestPressed():
        await _handleCancelPressed(context);
      case ui_event.CancelTripConfirmed():
        _handleCancelTripConfirmed();
      case ui_event.MapRetryTriggered():
        _handleMapRetry();
      case ui_event.MapPickupMoved(:final point):
        _handlePickupMoved(context, point);
      case ui_event.MapDestinationMoved(:final point):
        _handleDestinationMoved(context, point);
      case ui_event.MapFollowModeRequested():
        _handleFollowModeRequested();
      case ui_event.MapRecenterRequested():
        _handleRecenterRequested();
      case ui_event.BannerActionTriggered():
      case ui_event.BannerDismissed():
      case ui_event.SheetDismissed():
        _handleSheetDismissed();
      case ui_event.MapOverlayDismissed():
        log(
          'HomeUiEventController: ignoring unhandled event ${event.runtimeType}.',
          name: 'HomeUiEventController',
        );
    }
  }

  void _handlePrimaryCta(BuildContext context, String ctaId) {
    log(
      'HomeUiEventController: primary cta triggered id=$ctaId.',
      name: 'HomeUiEventController',
    );
    switch (ctaId) {
      case 'confirm-pickup':
        _confirmPickup();
      case 'confirm-destination':
        _confirmDestination();
      case 'request-ride':
        _requestTrip();
      case 'retry-request':
        unawaited(hydratePresentation(context, allowResetOnEmpty: true));
      case 'reset-request':
        _resetRequest();
      case 'receipt-done':
        _resetRequest();
      default:
        log(
          'HomeUiEventController: unhandled primary cta $ctaId.',
          name: 'HomeUiEventController',
        );
    }
  }

  Future<void> _handleSheetAction(
    BuildContext context,
    String actionId,
    Map<String, dynamic>? metadata,
  ) async {
    log(
      'HomeUiEventController: sheet action triggered id=$actionId.',
      name: 'HomeUiEventController',
    );
    switch (actionId) {
      case 'pickup-query-changed':
        _handleQueryChanged(
          context,
          query: _queryFromMetadata(metadata),
          isPickup: true,
        );
      case 'destination-query-changed':
        _handleQueryChanged(
          context,
          query: _queryFromMetadata(metadata),
          isPickup: false,
        );
      case 'select-pickup-suggestion':
        _handleSuggestionSelection(context, metadata, isPickup: true);
      case 'select-destination-suggestion':
        _handleSuggestionSelection(context, metadata, isPickup: false);
      case 'cancel-pickup':
        _resetSelection();
      case 'use-current-location':
        await _handleUseCurrentLocation(context);
      case 'back-to-pickup':
        _backToPickup();
      case 'back-to-destination':
        _backToDestination();
      case 'edit-pickup':
        _editPickup();
      case 'edit-destination':
        _editDestination();
      case 'cancel-request':
      case 'show-cancel-modal':
        await _handleCancelPressed(context);
      case 'back-to-home':
        _handleBackToHome();
      case 'request-again':
        _handleRequestAgain();
      case 'close-request':
        _handleCloseRequest();
      case 'request-extension':
        _tripUiCubit.requestExtension();
      case 'retry-driver-details':
        _tripUiCubit.reloadDriverDetails();
      case 'retry-destination-search':
        _retryDestinationSearch(context);
      case 'enable-location-permission':
        await _handleLocationPermissionAction(metadata);
      default:
        log(
          'HomeUiEventController: unhandled sheet action $actionId.',
          name: 'HomeUiEventController',
        );
    }
  }

  void _handleSavedLocationSelection(
    BuildContext context,
    Map<String, dynamic> metadata, {
    required bool isPickup,
  }) {
    final latitude = metadata['latitude'] as double?;
    final longitude = metadata['longitude'] as double?;
    final label = metadata['label'] as String? ?? '';
    if (latitude == null || longitude == null) {
      log(
        'HomeUiEventController: invalid saved location metadata.',
        name: 'HomeUiEventController',
      );
      return;
    }
    final point = GeoPoint(latitude: latitude, longitude: longitude);
    log(
      'HomeUiEventController: applying saved location selection '
      'isPickup=$isPickup lat=$latitude lng=$longitude.',
      name: 'HomeUiEventController',
    );
    FocusManager.instance.primaryFocus?.unfocus();
    log(
      'HomeUiEventController: keyboard dismissed after saved location selection.',
      name: 'HomeUiEventController',
    );
    if (isPickup) {
      _searchCubit.setPickupQuery(label);
      _tripUiCubit.updatePickupPoint(point);
      _tripUiCubit.updatePickupLabel(label);
    } else {
      _searchCubit.setDestinationQuery(label);
      final current = _tripUiCubit.state;
      if (current is NoActiveTrip) {
        _tripUiCubit.transitionTo(
          PickupSelectionState(
            selectedDestination: point,
            pickupLabel: current.pickupLabel,
            destinationLabel: label,
          ),
        );
        _tripUiCubit.updateDestinationLabel(label);
        _requestPickupFromDeviceLocation(context);
        return;
      }
      _tripUiCubit.updateDestinationPoint(point);
      _tripUiCubit.updateDestinationLabel(label);
    }
  }

  void _handleQueryChanged(
    BuildContext context, {
    required String query,
    required bool isPickup,
  }) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    log(
      'HomeUiEventController: query changed '
      'isPickup=$isPickup locale=$locale.',
      name: 'HomeUiEventController',
    );
    if (isPickup) {
      _searchCubit.updatePickupQuery(query: query, locale: locale);
    } else {
      _searchCubit.updateDestinationQuery(query: query, locale: locale);
    }
  }

  void _retryDestinationSearch(BuildContext context) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    _searchCubit.retryDestinationSearch(locale: locale);
  }

  Future<void> _handleLocationPermissionAction(
    Map<String, dynamic>? metadata,
  ) async {
    final openSettings = metadata?['openSettings'] == true;
    try {
      if (openSettings) {
        log(
          'HomeUiEventController: opening location permission settings.',
          name: 'HomeUiEventController',
        );
        await _openLocationPermissionSettingsUseCase();
      } else {
        log(
          'HomeUiEventController: requesting location permission.',
          name: 'HomeUiEventController',
        );
        await _requestLocationPermissionUseCase();
      }
    } catch (error, stackTrace) {
      log(
        'HomeUiEventController: location permission action failed.',
        name: 'HomeUiEventController',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  String _queryFromMetadata(Map<String, dynamic>? metadata) {
    final query = metadata?['query'];
    if (query is String) {
      return query;
    }
    return '';
  }

  void _handleSuggestionSelection(
    BuildContext context,
    Map<String, dynamic>? metadata, {
    required bool isPickup,
  }) {
    if (metadata == null) {
      log(
        'HomeUiEventController: suggestion metadata missing.',
        name: 'HomeUiEventController',
      );
      return;
    }
    final label = metadata['label'];
    final latitude = metadata['latitude'];
    final longitude = metadata['longitude'];
    if (label is! String || latitude is! double || longitude is! double) {
      log(
        'HomeUiEventController: invalid suggestion metadata.',
        name: 'HomeUiEventController',
      );
      return;
    }
    final point = GeoPoint(latitude: latitude, longitude: longitude);
    log(
      'HomeUiEventController: suggestion selected '
      'isPickup=$isPickup label=$label.',
      name: 'HomeUiEventController',
    );
    FocusManager.instance.primaryFocus?.unfocus();
    log(
      'HomeUiEventController: keyboard dismissed after suggestion selection.',
      name: 'HomeUiEventController',
    );
    if (isPickup) {
      _searchCubit.setPickupQuery(label);
      _tripUiCubit.updatePickupPoint(point);
      _tripUiCubit.updatePickupLabel(label);
      return;
    }

    _searchCubit.setDestinationQuery(label);
    final current = _tripUiCubit.state;
    if (current is NoActiveTrip) {
      _tripUiCubit.transitionTo(
        PickupSelectionState(
          selectedDestination: point,
          pickupLabel: current.pickupLabel,
          destinationLabel: label,
        ),
      );
      _tripUiCubit.updateDestinationLabel(label);
      _requestPickupFromDeviceLocation(context);
      return;
    }
    _tripUiCubit.updateDestinationPoint(point);
    _tripUiCubit.updateDestinationLabel(label);
  }

  void _requestPickupFromDeviceLocation(BuildContext context) {
    unawaited(_prefillPickupFromDeviceLocation(context));
  }

  Future<void> _prefillPickupFromDeviceLocation(BuildContext context) async {
    log(
      'HomeUiEventController: prefill pickup from device location requested.',
      name: 'HomeUiEventController',
    );
    _tripUiCubit.setPickupLocating(isLocating: true);
    try {
      final point = await _tripUiCubit.fetchLatestPickupPoint();
      if (point == null) {
        log(
          'HomeUiEventController: device location unavailable for pickup prefill.',
          name: 'HomeUiEventController',
        );
        return;
      }
      _tripUiCubit.updatePickupPoint(point);
      if (!context.mounted) {
        log(
          'HomeUiEventController: pickup prefill skipped (context unmounted).',
          name: 'HomeUiEventController',
        );
        return;
      }
      final locale = Localizations.localeOf(context).toLanguageTag();
      _searchCubit.resolvePickupLabelFromPoint(
        point: point,
        locale: locale,
        onResolved: (label) {
          _tripUiCubit.updatePickupLabel(label ?? '');
        },
      );
    } finally {
      _tripUiCubit.setPickupLocating(isLocating: false);
    }
  }

  void _confirmPickup() {
    log(
      'HomeUiEventController: confirm pickup selection.',
      name: 'HomeUiEventController',
    );
    final current = _tripUiCubit.state;
    if (current is NoActiveTrip) {
      _tripUiCubit.transitionTo(const PickupSelectionState());
      return;
    }
    if (current is PickupSelectionState) {
      _tripUiCubit.transitionTo(
        DestinationSelectionState(
          selectedPickup: current.selectedPickup,
          selectedDestination: current.selectedDestination,
          pickupLabel: current.pickupLabel,
          destinationLabel: current.destinationLabel,
          previewRoute: current.previewRoute,
          previewEstimate: current.previewEstimate,
          previewCancellationPolicy: current.previewCancellationPolicy,
          isEstimating: current.isEstimating,
          previewEstimateFailed: current.previewEstimateFailed,
          isMockData: current.isMockData,
        ),
      );
      return;
    }
  }

  void _confirmDestination() {
    log(
      'HomeUiEventController: confirm destination selection.',
      name: 'HomeUiEventController',
    );
    final current = _tripUiCubit.state;
    if (current is DestinationSelectionState) {
      final pickup = current.selectedPickup;
      final destination = current.selectedDestination;
      if (pickup != null && destination != null) {
        _tripUiCubit.transitionTo(
          TripPreviewState(
            selectedPickup: pickup,
            selectedDestination: destination,
            pickupLabel: current.pickupLabel,
            destinationLabel: current.destinationLabel,
            previewRoute: current.previewRoute,
            previewEstimate: current.previewEstimate,
            previewCancellationPolicy: current.previewCancellationPolicy,
            isEstimating: current.isEstimating,
            previewEstimateFailed: current.previewEstimateFailed,
            isMockData: current.isMockData,
          ),
        );
        _tripUiCubit.prepareTripPreview();
      } else {
        log(
          'HomeUiEventController: cannot confirm destination - missing locations.',
          name: 'HomeUiEventController',
        );
      }
    }
  }

  void _backToPickup() {
    log(
      'HomeUiEventController: back to pickup selection.',
      name: 'HomeUiEventController',
    );
    final current = _tripUiCubit.state;
    _tripUiCubit.transitionTo(
      PickupSelectionState(
        selectedPickup: current.pickupPoint,
        selectedDestination: current.destinationPoint,
        pickupLabel: current.pickupLabel,
        destinationLabel: current.destinationLabel,
        previewRoute: current.previewRoute,
        previewEstimate: current.previewEstimate,
        previewCancellationPolicy: current.previewCancellationPolicy,
        isEstimating: current.isEstimating,
        previewEstimateFailed: current.previewEstimateFailed,
        isMockData: current.isMockData,
      ),
    );
  }

  void _backToDestination() {
    log(
      'HomeUiEventController: back to destination selection.',
      name: 'HomeUiEventController',
    );
    final current = _tripUiCubit.state;
    _tripUiCubit.transitionTo(
      DestinationSelectionState(
        selectedPickup: current.pickupPoint,
        selectedDestination: current.destinationPoint,
        pickupLabel: current.pickupLabel,
        destinationLabel: current.destinationLabel,
        previewRoute: current.previewRoute,
        previewEstimate: current.previewEstimate,
        previewCancellationPolicy: current.previewCancellationPolicy,
        isEstimating: current.isEstimating,
        previewEstimateFailed: current.previewEstimateFailed,
        isMockData: current.isMockData,
      ),
    );
  }

  void _editPickup() {
    final current = _tripUiCubit.state;
    final pickup = current.pickupPoint;
    final destination = current.destinationPoint;
    log(
      'HomeUiEventController: edit pickup triggered '
      'pickup=$pickup destination=$destination.',
      name: 'HomeUiEventController',
    );
    _tripUiCubit.transitionTo(
      PickupSelectionState(
        selectedPickup: pickup,
        selectedDestination: destination,
        pickupLabel: current.pickupLabel,
        destinationLabel: current.destinationLabel,
        previewRoute: current.previewRoute,
        previewEstimate: current.previewEstimate,
        previewCancellationPolicy: current.previewCancellationPolicy,
        isEstimating: current.isEstimating,
        previewEstimateFailed: current.previewEstimateFailed,
        isMockData: current.isMockData,
      ),
    );
  }

  void _editDestination() {
    final current = _tripUiCubit.state;
    final pickup = current.pickupPoint;
    final destination = current.destinationPoint;
    log(
      'HomeUiEventController: edit destination triggered '
      'pickup=$pickup destination=$destination.',
      name: 'HomeUiEventController',
    );
    _tripUiCubit.transitionTo(
      DestinationSelectionState(
        selectedPickup: pickup,
        selectedDestination: destination,
        pickupLabel: current.pickupLabel,
        destinationLabel: current.destinationLabel,
        previewRoute: current.previewRoute,
        previewEstimate: current.previewEstimate,
        previewCancellationPolicy: current.previewCancellationPolicy,
        isEstimating: current.isEstimating,
        previewEstimateFailed: current.previewEstimateFailed,
        isMockData: current.isMockData,
      ),
    );
  }

  void _requestTrip() {
    log(
      'HomeUiEventController: requesting trip from preview.',
      name: 'HomeUiEventController',
    );
    _tripUiCubit.requestRide(clientId: _clientId);
  }

  void _resetSelection() {
    log(
      'HomeUiEventController: resetting pickup selection.',
      name: 'HomeUiEventController',
    );
    _tripUiCubit.transitionTo(const NoActiveTrip());
  }

  Future<void> _handleUseCurrentLocation(BuildContext context) async {
    log(
      'HomeUiEventController: use current location triggered.',
      name: 'HomeUiEventController',
    );
    log(
      'HomeUiEventController: requesting device location from data layer.',
      name: 'HomeUiEventController',
    );
    _tripUiCubit.setPickupLocationFailed(isFailed: false);
    _tripUiCubit.setPickupLocating(isLocating: true);
    GeoPoint? point;
    try {
      point = await _tripUiCubit.fetchLatestPickupPoint();
    } finally {
      _tripUiCubit.setPickupLocating(isLocating: false);
    }
    if (!context.mounted) {
      return;
    }
    if (point == null) {
      log(
        'HomeUiEventController: current location unavailable.',
        name: 'HomeUiEventController',
      );
      _tripUiCubit.setPickupLocationFailed(isFailed: true);
      return;
    }
    _tripUiCubit.setPickupLocationFailed(isFailed: false);
    log(
      'HomeUiEventController: device location resolved '
      'lat=${point.latitude} lng=${point.longitude}.',
      name: 'HomeUiEventController',
    );

    final current = _tripUiCubit.state;
    if (current is NoActiveTrip) {
      _tripUiCubit.transitionTo(
        PickupSelectionState(
          selectedPickup: point,
          selectedDestination: current.destinationPoint,
          pickupLabel: current.pickupLabel,
          destinationLabel: current.destinationLabel,
          previewRoute: current.previewRoute,
          previewEstimate: current.previewEstimate,
          previewCancellationPolicy: current.previewCancellationPolicy,
          isEstimating: current.isEstimating,
          previewEstimateFailed: current.previewEstimateFailed,
          isMockData: current.isMockData,
        ),
      );
      log(
        'HomeUiEventController: pickup draft set with new location '
        'state=${_tripUiCubit.state.name}.',
        name: 'HomeUiEventController',
      );
    } else {
      _tripUiCubit.updatePickupPoint(point);
      log(
        'HomeUiEventController: pickup draft updated '
        'state=${_tripUiCubit.state.name}.',
        name: 'HomeUiEventController',
      );
    }

    final locale = Localizations.localeOf(context).toLanguageTag();
    _searchCubit.resolvePickupLabelFromPoint(
      point: point,
      locale: locale,
      onResolved: (label) {
        _tripUiCubit.updatePickupLabel(label ?? '');
      },
    );
  }

  Future<void> _handleCancelPressed(BuildContext context) async {
    log(
      'HomeUiEventController: cancel pressed.',
      name: 'HomeUiEventController',
    );
    if (_tripUiCubit.state.isCancelling) {
      log(
        'HomeUiEventController: cancel ignored (already cancelling).',
        name: 'HomeUiEventController',
      );
      return;
    }

    // Fetch policy for both request and active trip
    HomeTripCancellationPolicy? policy;
    try {
      policy = await _cancellationPolicyService.fetchPolicy();
      log(
        'HomeUiEventController: cancellation policy resolved.',
        name: 'HomeUiEventController',
      );
    } catch (error, stackTrace) {
      log(
        'HomeUiEventController: cancellation policy fetch failed.',
        name: 'HomeUiEventController',
        error: error,
        stackTrace: stackTrace,
      );
    }

    if (!context.mounted) {
      return;
    }

    // Get current trip status to calculate fees
    final tripStatus = _tripUiCubit.state.activeTrip?.status;

    final confirmed = await CancelConfirmSheet.show(
      context: context,
      policy: policy,
      tripStatus: tripStatus,
    );

    if (!context.mounted) {
      return;
    }

    if (confirmed == true) {
      log(
        'HomeUiEventController: cancel confirmed (status: ${tripStatus?.name ?? "none"}).',
        name: 'HomeUiEventController',
      );
      await handle(context, const ui_event.CancelTripConfirmed());
    }
  }

  Future<void> hydratePresentation(
    BuildContext context, {
    bool allowResetOnEmpty = false,
  }) async {
    log(
      'HomeUiEventController: hydrate presentation started.',
      name: 'HomeUiEventController',
    );

    Trip? hydratedTrip;
    try {
      hydratedTrip = await _tripUiCubit.hydrateActiveTrip();
    } catch (error, stackTrace) {
      log(
        'HomeUiEventController: hydration failed.',
        name: 'HomeUiEventController',
        error: error,
        stackTrace: stackTrace,
      );
      _tripUiCubit.transitionTo(const RecoveryRequiredState());
      return;
    }

    if (hydratedTrip == null) {
      log(
        'HomeUiEventController: no active trip found during hydration.',
        name: 'HomeUiEventController',
      );
      if (allowResetOnEmpty) {
        _tripUiCubit.transitionTo(const NoActiveTrip());
      }
      return;
    }
  }

  void _handleCancelTripConfirmed() {
    log(
      'HomeUiEventController: dispatching CancelTripConfirmed.',
      name: 'HomeUiEventController',
    );
    final state = _tripUiCubit.state;
    if (state.activeTrip == null) {
      unawaited(_tripUiCubit.resetRequest());
      return;
    }
    unawaited(_tripUiCubit.cancelTrip());
    _tripUiCubit.transitionTo(const CanceledState());
  }

  void _resetRequest() {
    log(
      'HomeUiEventController: resetting request flow.',
      name: 'HomeUiEventController',
    );
    unawaited(_tripUiCubit.resetRequest());
  }

  void _handleBackToHome() {
    log(
      'HomeUiEventController: back to home requested.',
      name: 'HomeUiEventController',
    );
    handleExitToHome();
  }

  void _handleRequestAgain() {
    log(
      'HomeUiEventController: request again requested.',
      name: 'HomeUiEventController',
    );
    _resetRequest();
  }

  void _handleCloseRequest() {
    log(
      'HomeUiEventController: close request requested.',
      name: 'HomeUiEventController',
    );
    handleExitToHome();
  }

  void _handleMapRetry() {
    log(
      'HomeUiEventController: retrying map load.',
      name: 'HomeUiEventController',
    );
    _tripUiCubit.reloadDrivers();
  }

  void _handlePickupMoved(BuildContext context, GeoPoint point) {
    log(
      'HomeUiEventController: pickup pin moved '
      'lat=${point.latitude} lng=${point.longitude}.',
      name: 'HomeUiEventController',
    );
    _tripUiCubit.updatePickupPoint(point);
    final locale = Localizations.localeOf(context).toLanguageTag();
    _searchCubit.resolvePickupLabelFromPoint(
      point: point,
      locale: locale,
      onResolved: (label) {
        _tripUiCubit.updatePickupLabel(label ?? '');
      },
    );
  }

  void _handleDestinationMoved(BuildContext context, GeoPoint point) {
    log(
      'HomeUiEventController: destination pin moved '
      'lat=${point.latitude} lng=${point.longitude}.',
      name: 'HomeUiEventController',
    );
    _tripUiCubit.updateDestinationPoint(point);
    final locale = Localizations.localeOf(context).toLanguageTag();
    _searchCubit.resolveDestinationLabelFromPoint(
      point: point,
      locale: locale,
      onResolved: (label) {
        _tripUiCubit.updateDestinationLabel(label ?? '');
      },
    );
  }

  void _handleFollowModeRequested() {
    log(
      'HomeUiEventController: follow mode restore requested.',
      name: 'HomeUiEventController',
    );
    _tripUiCubit.restoreFollowMode();
  }

  void _handleRecenterRequested() {
    log(
      'HomeUiEventController: preview recenter requested.',
      name: 'HomeUiEventController',
    );
    _tripUiCubit.recenterPreviewBounds();
  }

  void _handleSheetDismissed() {
    final current = _tripUiCubit.state;
    log(
      'HomeUiEventController: sheet dismissed state=${current.name}.',
      name: 'HomeUiEventController',
    );
    switch (current) {
      case PickupSelectionState():
        _resetSelection();
      case DestinationSelectionState():
        _backToPickup();
      case TripPreviewState():
        _backToDestination();
      case MatchingSearchingState():
      case MatchFailedState():
      case CanceledState():
      case DriverCanceledState():
      case RecoveryRequiredState():
        _resetRequest();
      case NoActiveTrip():
      case RequestSubmittingState():
      case AssignedPendingState():
      case DriverEnRouteState():
      case ArrivedAtPickupState():
      case InTripState():
      case ArrivedDestinationState():
      case FinalizationWindowState():
      case CompletedReceiptState():
        log(
          'HomeUiEventController: sheet dismissed ignored for state=${current.name}.',
          name: 'HomeUiEventController',
        );
    }
  }
}
