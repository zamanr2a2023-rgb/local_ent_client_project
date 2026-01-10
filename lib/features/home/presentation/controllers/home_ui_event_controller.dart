import 'dart:developer';

import '../../../../app/home/controller/trip_ui_state.dart';
import '../../../../app/home/models/ui_event.dart';
import '../bloc/client_request_ride_cubit.dart';
import '../bloc/trip_ui_cubit.dart';

class HomeUiEventController {
  HomeUiEventController({
    required TripUiCubit tripUiCubit,
    required ClientRequestRideCubit requestRideCubit,
  })  : _tripUiCubit = tripUiCubit,
        _requestRideCubit = requestRideCubit;

  final TripUiCubit _tripUiCubit;
  final ClientRequestRideCubit _requestRideCubit;

  void handle(UiEvent event) {
    log(
      'HomeUiEventController: handling event ${event.runtimeType}.',
      name: 'HomeUiEventController',
    );
    switch (event) {
      case PrimaryCtaTriggered(:final ctaId):
        _handlePrimaryCta(ctaId);
      case SheetActionTriggered(:final actionId):
        _handleSheetAction(actionId);
      case MapRetryTriggered():
        _handleMapRetry();
      case BannerActionTriggered():
      case BannerDismissed():
      case SheetDismissed():
      case MapOverlayDismissed():
        log(
          'HomeUiEventController: ignoring unhandled event ${event.runtimeType}.',
          name: 'HomeUiEventController',
        );
    }
  }

  void _handlePrimaryCta(String ctaId) {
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
      case 'reset-request':
        _resetRequest();
      default:
        log(
          'HomeUiEventController: unhandled primary cta $ctaId.',
          name: 'HomeUiEventController',
        );
    }
  }

  void _handleSheetAction(String actionId) {
    log(
      'HomeUiEventController: sheet action triggered id=$actionId.',
      name: 'HomeUiEventController',
    );
    switch (actionId) {
      case 'cancel-pickup':
        _resetSelection();
      case 'back-to-pickup':
        _backToPickup();
      case 'back-to-destination':
        _backToDestination();
      case 'cancel-request':
        _cancelRequest();
      case 'confirm-cancel-trip':
        _requestRideCubit.cancelTrip();
      case 'request-extension':
        _requestRideCubit.requestExtension();
      case 'retry-driver-details':
        _requestRideCubit.reloadDriverDetails();
      default:
        log(
          'HomeUiEventController: unhandled sheet action $actionId.',
          name: 'HomeUiEventController',
        );
    }
  }

  void _confirmPickup() {
    log(
      'HomeUiEventController: confirm pickup selection.',
      name: 'HomeUiEventController',
    );
    if (_tripUiCubit.state is NoActiveTrip) {
      _tripUiCubit.transitionTo(const PickupSelectionState());
    }
    _tripUiCubit.transitionTo(const DestinationSelectionState());
  }

  void _confirmDestination() {
    log(
      'HomeUiEventController: confirm destination selection.',
      name: 'HomeUiEventController',
    );
    _tripUiCubit.transitionTo(const TripPreviewState());
  }

  void _backToPickup() {
    log(
      'HomeUiEventController: back to pickup selection.',
      name: 'HomeUiEventController',
    );
    _tripUiCubit.transitionTo(const PickupSelectionState());
  }

  void _backToDestination() {
    log(
      'HomeUiEventController: back to destination selection.',
      name: 'HomeUiEventController',
    );
    _tripUiCubit.transitionTo(const DestinationSelectionState());
  }

  void _requestTrip() {
    log(
      'HomeUiEventController: requesting trip from preview.',
      name: 'HomeUiEventController',
    );
    _tripUiCubit.transitionTo(const RequestSubmittingState());
    _requestRideCubit.requestRide();
  }

  void _resetSelection() {
    log(
      'HomeUiEventController: resetting pickup selection.',
      name: 'HomeUiEventController',
    );
    _tripUiCubit.transitionTo(const NoActiveTrip());
  }

  void _cancelRequest() {
    log(
      'HomeUiEventController: cancelling request.',
      name: 'HomeUiEventController',
    );
    final state = _requestRideCubit.state;
    if (state.activeTrip == null) {
      _requestRideCubit.resetRequest();
      _tripUiCubit.transitionTo(const NoActiveTrip());
      return;
    }
    _requestRideCubit.cancelTrip();
    _tripUiCubit.transitionTo(const CanceledState());
  }

  void _resetRequest() {
    log(
      'HomeUiEventController: resetting request flow.',
      name: 'HomeUiEventController',
    );
    _requestRideCubit.resetRequest();
    _tripUiCubit.transitionTo(const NoActiveTrip());
  }

  void _handleMapRetry() {
    log(
      'HomeUiEventController: retrying map load.',
      name: 'HomeUiEventController',
    );
    _requestRideCubit.reloadDrivers();
  }
}
