import '../../../features/trips/domain/entities/geo_point.dart';

sealed class TripUiState {
  const TripUiState({this.followModeRevision = 0});

  String get name;

  /// Pickup location - only populated in states after initial selection
  GeoPoint? get pickupPoint => null;

  /// Destination location - only populated in states after selection
  GeoPoint? get destinationPoint => null;

  final int followModeRevision;

  @override
  bool operator ==(Object other) {
    return other is TripUiState &&
        other.runtimeType == runtimeType &&
        other.followModeRevision == followModeRevision;
  }

  @override
  int get hashCode => Object.hash(runtimeType, followModeRevision);

  @override
  String toString() => name;
}

final class NoActiveTrip extends TripUiState {
  const NoActiveTrip({super.followModeRevision});

  @override
  String get name => 'noActiveTrip';
}

final class PickupSelectionState extends TripUiState {
  const PickupSelectionState({
    this.selectedPickup,
    this.selectedDestination,
    super.followModeRevision,
  });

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
        other.selectedDestination == selectedDestination &&
        other.followModeRevision == followModeRevision;
  }

  @override
  int get hashCode =>
      Object.hash(selectedPickup, selectedDestination, followModeRevision);
}

final class DestinationSelectionState extends TripUiState {
  const DestinationSelectionState({
    this.selectedPickup,
    this.selectedDestination,
    super.followModeRevision,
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
        other.selectedDestination == selectedDestination &&
        other.followModeRevision == followModeRevision;
  }

  @override
  int get hashCode =>
      Object.hash(selectedPickup, selectedDestination, followModeRevision);
}

final class TripPreviewState extends TripUiState {
  const TripPreviewState({
    required this.selectedPickup,
    required this.selectedDestination,
    super.followModeRevision,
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
        other.selectedDestination == selectedDestination &&
        other.followModeRevision == followModeRevision;
  }

  @override
  int get hashCode =>
      Object.hash(selectedPickup, selectedDestination, followModeRevision);
}

final class RequestSubmittingState extends TripUiState {
  const RequestSubmittingState({
    required this.selectedPickup,
    required this.selectedDestination,
    super.followModeRevision,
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
        other.selectedDestination == selectedDestination &&
        other.followModeRevision == followModeRevision;
  }

  @override
  int get hashCode =>
      Object.hash(selectedPickup, selectedDestination, followModeRevision);
}

final class MatchingSearchingState extends TripUiState {
  const MatchingSearchingState({super.followModeRevision});

  @override
  String get name => 'matchingSearching';
}

final class AssignedPendingState extends TripUiState {
  const AssignedPendingState({super.followModeRevision});

  @override
  String get name => 'assignedPending';
}

final class DriverEnRouteState extends TripUiState {
  const DriverEnRouteState({super.followModeRevision});

  @override
  String get name => 'driverEnRoute';
}

final class ArrivedAtPickupState extends TripUiState {
  const ArrivedAtPickupState({super.followModeRevision});

  @override
  String get name => 'arrivedAtPickup';
}

final class InTripState extends TripUiState {
  const InTripState({super.followModeRevision});

  @override
  String get name => 'inTrip';
}

final class ArrivedDestinationState extends TripUiState {
  const ArrivedDestinationState({super.followModeRevision});

  @override
  String get name => 'arrivedDestination';
}

final class FinalizationWindowState extends TripUiState {
  const FinalizationWindowState({super.followModeRevision});

  @override
  String get name => 'finalizationWindow';
}

final class CompletedReceiptState extends TripUiState {
  const CompletedReceiptState({super.followModeRevision});

  @override
  String get name => 'completedReceipt';
}

final class CanceledState extends TripUiState {
  const CanceledState({super.followModeRevision});

  @override
  String get name => 'canceled';
}

final class DriverCanceledState extends TripUiState {
  const DriverCanceledState({super.followModeRevision});

  @override
  String get name => 'driverCanceled';
}

final class MatchFailedState extends TripUiState {
  const MatchFailedState({super.followModeRevision});

  @override
  String get name => 'matchFailed';
}

final class RecoveryRequiredState extends TripUiState {
  const RecoveryRequiredState({super.followModeRevision});

  @override
  String get name => 'recoveryRequired';
}
