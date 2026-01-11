import '../../../features/trips/domain/entities/geo_point.dart';

sealed class TripUiState {
  const TripUiState();

  String get name;

  /// Pickup location - only populated in states after initial selection
  GeoPoint? get pickupPoint => null;

  /// Destination location - only populated in states after selection
  GeoPoint? get destinationPoint => null;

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
  const PickupSelectionState({this.selectedPickup, this.selectedDestination});

  final GeoPoint? selectedPickup;
  final GeoPoint? selectedDestination;

  @override
  GeoPoint? get pickupPoint => selectedPickup;

  @override
  GeoPoint? get destinationPoint => selectedDestination;

  @override
  String get name => 'pickupSelection';

  @override
  bool operator ==(Object other) {
    return other is PickupSelectionState &&
        other.selectedPickup == selectedPickup &&
        other.selectedDestination == selectedDestination;
  }

  @override
  int get hashCode => Object.hash(selectedPickup, selectedDestination);
}

final class DestinationSelectionState extends TripUiState {
  const DestinationSelectionState({
    this.selectedPickup,
    this.selectedDestination,
  });

  final GeoPoint? selectedPickup;
  final GeoPoint? selectedDestination;

  @override
  GeoPoint? get pickupPoint => selectedPickup;

  @override
  GeoPoint? get destinationPoint => selectedDestination;

  @override
  String get name => 'destinationSelection';

  @override
  bool operator ==(Object other) {
    return other is DestinationSelectionState &&
        other.selectedPickup == selectedPickup &&
        other.selectedDestination == selectedDestination;
  }

  @override
  int get hashCode => Object.hash(selectedPickup, selectedDestination);
}

final class TripPreviewState extends TripUiState {
  const TripPreviewState({
    required this.selectedPickup,
    required this.selectedDestination,
  });

  final GeoPoint selectedPickup;
  final GeoPoint selectedDestination;

  @override
  GeoPoint get pickupPoint => selectedPickup;

  @override
  GeoPoint get destinationPoint => selectedDestination;

  @override
  String get name => 'tripPreview';

  @override
  bool operator ==(Object other) {
    return other is TripPreviewState &&
        other.selectedPickup == selectedPickup &&
        other.selectedDestination == selectedDestination;
  }

  @override
  int get hashCode => Object.hash(selectedPickup, selectedDestination);
}

final class RequestSubmittingState extends TripUiState {
  const RequestSubmittingState({
    required this.selectedPickup,
    required this.selectedDestination,
  });

  final GeoPoint selectedPickup;
  final GeoPoint selectedDestination;

  @override
  GeoPoint get pickupPoint => selectedPickup;

  @override
  GeoPoint get destinationPoint => selectedDestination;

  @override
  String get name => 'requestSubmitting';

  @override
  bool operator ==(Object other) {
    return other is RequestSubmittingState &&
        other.selectedPickup == selectedPickup &&
        other.selectedDestination == selectedDestination;
  }

  @override
  int get hashCode => Object.hash(selectedPickup, selectedDestination);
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
