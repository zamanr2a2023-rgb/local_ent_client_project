import '../../../trips/domain/entities/trip_status.dart';
import '../bloc/trip_ui_state.dart';

class TripUiStateMapper {
  const TripUiStateMapper();

  TripUiState fromStatus(TripStatus? status) {
    if (status == null) {
      return TripUiState.noActiveTrip;
    }

    switch (status) {
      case TripStatus.requested:
        return TripUiState.matchingSearching;
      case TripStatus.assigned:
        return TripUiState.assignedPending;
      case TripStatus.accepted:
      case TripStatus.enRoute:
        return TripUiState.driverEnRoute;
      case TripStatus.arrived:
        return TripUiState.arrivedAtPickup;
      case TripStatus.inTrip:
        return TripUiState.inTrip;
      case TripStatus.atDestination:
        return TripUiState.arrivedDestination;
      case TripStatus.extensionWindow:
        return TripUiState.finalizationWindow;
      case TripStatus.finalized:
      case TripStatus.charged:
        return TripUiState.completedReceipt;
      case TripStatus.declined:
        return TripUiState.matchFailed;
      case TripStatus.cancelledByClient:
        return TripUiState.canceled;
      case TripStatus.cancelledByDriver:
        return TripUiState.driverCanceled;
      case TripStatus.noShow:
        return TripUiState.recoveryRequired;
    }
  }
}
