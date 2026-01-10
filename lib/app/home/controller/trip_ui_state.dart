sealed class TripUiState {
  const TripUiState();

  String get name;

  @override
  bool operator ==(Object other) {
    return other is TripUiState && other.runtimeType == runtimeType;
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() => name;
}

final class NoActiveTrip extends TripUiState {
  const NoActiveTrip();

  @override
  String get name => 'noActiveTrip';
}

final class PickupSelectionState extends TripUiState {
  const PickupSelectionState();

  @override
  String get name => 'pickupSelection';
}

final class DestinationSelectionState extends TripUiState {
  const DestinationSelectionState();

  @override
  String get name => 'destinationSelection';
}

final class TripPreviewState extends TripUiState {
  const TripPreviewState();

  @override
  String get name => 'tripPreview';
}

final class RequestSubmittingState extends TripUiState {
  const RequestSubmittingState();

  @override
  String get name => 'requestSubmitting';
}

final class MatchingSearchingState extends TripUiState {
  const MatchingSearchingState();

  @override
  String get name => 'matchingSearching';
}

final class AssignedPendingState extends TripUiState {
  const AssignedPendingState();

  @override
  String get name => 'assignedPending';
}

final class DriverEnRouteState extends TripUiState {
  const DriverEnRouteState();

  @override
  String get name => 'driverEnRoute';
}

final class ArrivedAtPickupState extends TripUiState {
  const ArrivedAtPickupState();

  @override
  String get name => 'arrivedAtPickup';
}

final class InTripState extends TripUiState {
  const InTripState();

  @override
  String get name => 'inTrip';
}

final class ArrivedDestinationState extends TripUiState {
  const ArrivedDestinationState();

  @override
  String get name => 'arrivedDestination';
}

final class FinalizationWindowState extends TripUiState {
  const FinalizationWindowState();

  @override
  String get name => 'finalizationWindow';
}

final class CompletedReceiptState extends TripUiState {
  const CompletedReceiptState();

  @override
  String get name => 'completedReceipt';
}

final class CanceledState extends TripUiState {
  const CanceledState();

  @override
  String get name => 'canceled';
}

final class DriverCanceledState extends TripUiState {
  const DriverCanceledState();

  @override
  String get name => 'driverCanceled';
}

final class MatchFailedState extends TripUiState {
  const MatchFailedState();

  @override
  String get name => 'matchFailed';
}

final class RecoveryRequiredState extends TripUiState {
  const RecoveryRequiredState();

  @override
  String get name => 'recoveryRequired';
}
