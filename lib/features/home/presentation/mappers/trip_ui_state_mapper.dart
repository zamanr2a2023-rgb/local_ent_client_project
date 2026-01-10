import 'dart:developer';

import '../../../trips/domain/entities/trip_status.dart';
import '../bloc/trip_ui_state.dart';

class TripUiStateMapper {
  const TripUiStateMapper();

  TripUiState fromStatus(TripStatus? status) {
    if (status == null) {
      log(
        'TripUiStateMapper: status=<null> -> ${TripUiState.noActiveTrip.name}.',
        name: 'TripUiStateMapper',
      );
      return TripUiState.noActiveTrip;
    }

    final nextState = switch (status) {
      case TripStatus.requested:
        TripUiState.matchingSearching;
      case TripStatus.assigned:
        TripUiState.assignedPending;
      case TripStatus.accepted:
      case TripStatus.enRoute:
        TripUiState.driverEnRoute;
      case TripStatus.arrived:
        TripUiState.arrivedAtPickup;
      case TripStatus.inTrip:
        TripUiState.inTrip;
      case TripStatus.atDestination:
        TripUiState.arrivedDestination;
      case TripStatus.extensionWindow:
        TripUiState.finalizationWindow;
      case TripStatus.finalized:
      case TripStatus.charged:
        TripUiState.completedReceipt;
      case TripStatus.declined:
        TripUiState.matchFailed;
      case TripStatus.cancelledByClient:
        TripUiState.canceled;
      case TripStatus.cancelledByDriver:
        TripUiState.driverCanceled;
      case TripStatus.noShow:
        TripUiState.recoveryRequired;
    };

    log(
      'TripUiStateMapper: status=${status.name} -> ${nextState.name}.',
      name: 'TripUiStateMapper',
    );
    return nextState;
  }
}
