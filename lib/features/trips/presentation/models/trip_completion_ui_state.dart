import '../../domain/entities/trip.dart';
import '../../domain/entities/trip_post_charge_extension_status.dart';
import '../../domain/entities/trip_state.dart';

enum TripCompletionUiState {
  loadingSnapshot,
  chargingPending,
  chargedExtensionEligible,
  clientPrompt,
  driverPending,
  extensionActive,
  extensionChargeApplying,
  extensionClosed,
  ratingAvailable,
  ratingSubmitted,
  cancelled,
  errorMissingTrip,
  errorTripNotFound,
}

class TripCompletionUiStateResolver {
  const TripCompletionUiStateResolver();

  TripCompletionUiState forClient(Trip? trip, {required bool isLoading}) {
    if (isLoading) {
      return TripCompletionUiState.loadingSnapshot;
    }
    if (trip == null) {
      return TripCompletionUiState.errorTripNotFound;
    }
    if (_isCancelled(trip.state)) {
      return TripCompletionUiState.cancelled;
    }
    if (trip.state == TripState.completed) {
      return TripCompletionUiState.chargingPending;
    }
    final flow = trip.postChargeExtension;
    if (trip.state == TripState.chargeApplied && flow.isActive) {
      switch (flow.status) {
        case TripPostChargeExtensionStatus.clientPrompt:
          return TripCompletionUiState.clientPrompt;
        case TripPostChargeExtensionStatus.driverPending:
          return TripCompletionUiState.driverPending;
        case TripPostChargeExtensionStatus.active:
          return TripCompletionUiState.extensionActive;
        case TripPostChargeExtensionStatus.chargeApplying:
          return TripCompletionUiState.extensionChargeApplying;
        case TripPostChargeExtensionStatus.closed:
          return TripCompletionUiState.extensionClosed;
      }
    }
    if (trip.rating != null) {
      return TripCompletionUiState.ratingSubmitted;
    }
    if (trip.state == TripState.chargeApplied && trip.rating == null) {
      return TripCompletionUiState.ratingAvailable;
    }
    return TripCompletionUiState.extensionClosed;
  }

  TripCompletionUiState forDriver(Trip? trip, {required bool isLoading}) {
    if (isLoading) {
      return TripCompletionUiState.loadingSnapshot;
    }
    if (trip == null) {
      return TripCompletionUiState.errorTripNotFound;
    }
    if (_isCancelled(trip.state)) {
      return TripCompletionUiState.cancelled;
    }
    if (trip.state == TripState.completed) {
      return TripCompletionUiState.chargingPending;
    }
    final flow = trip.postChargeExtension;
    if (trip.state == TripState.chargeApplied && flow.isActive) {
      switch (flow.status) {
        case TripPostChargeExtensionStatus.clientPrompt:
          return TripCompletionUiState.clientPrompt;
        case TripPostChargeExtensionStatus.driverPending:
          return TripCompletionUiState.driverPending;
        case TripPostChargeExtensionStatus.active:
          return TripCompletionUiState.extensionActive;
        case TripPostChargeExtensionStatus.chargeApplying:
          return TripCompletionUiState.extensionChargeApplying;
        case TripPostChargeExtensionStatus.closed:
          return TripCompletionUiState.extensionClosed;
      }
    }
    return TripCompletionUiState.extensionClosed;
  }

  bool _isCancelled(TripState state) {
    return state == TripState.cancelledByClient ||
        state == TripState.cancelledByDriver;
  }
}
