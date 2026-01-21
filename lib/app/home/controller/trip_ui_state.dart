import '../../home/models/driver_details_status.dart';
import '../../../features/fleet/domain/entities/vehicle.dart';
import '../../../features/home/domain/entities/trip_preview.dart';
import '../../../features/map/domain/entities/driver_location.dart';
import '../../../features/map/domain/entities/map_availability_reason.dart';
import '../../../features/profiles/domain/entities/user_profile.dart';
import '../../../features/trips/domain/entities/geo_point.dart';
import '../../../features/trips/domain/entities/trip.dart';

enum TripUiMapStatus { loading, error, empty, ready }

sealed class TripUiState {
  const TripUiState({
    this.activeTrip,
    this.followModeRevision = 0,
    this.pickupLabel = '',
    this.destinationLabel = '',
    this.previewRoute,
    this.previewEstimate,
    this.previewCancellationPolicy,
    this.isEstimating = false,
    this.previewEstimateFailed = false,
    this.isMockData = false,
    this.mapStatus = TripUiMapStatus.loading,
    this.mapFailureReason,
    this.drivers = const [],
    this.driverProfile,
    this.vehicle,
    this.driverDetailsStatus = DriverDetailsStatus.idle,
    this.canRequestExtension = false,
    this.isCancelling = false,
    this.cancelFailed = false,
    this.isPickupLocating = false,
    this.isPickupLocationFailed = false,
    this.mapRecenterRevision = 0,
  });

  String get name;

  /// Pickup location - only populated in states after initial selection
  GeoPoint? get pickupPoint => null;

  /// Destination location - only populated in states after selection
  GeoPoint? get destinationPoint => null;

  /// Active trip data from domain updates, when available.
  final Trip? activeTrip;

  /// Display label for pickup location.
  final String pickupLabel;

  /// Display label for destination location.
  final String destinationLabel;

  /// Current map availability status.
  final TripUiMapStatus mapStatus;

  /// Reason for map unavailability when status is error.
  final MapAvailabilityReason? mapFailureReason;

  /// Available nearby drivers (used for map overlays).
  final List<DriverLocation> drivers;

  /// Active trip driver profile details.
  final UserProfile? driverProfile;

  /// Active trip vehicle details.
  final Vehicle? vehicle;

  /// Driver details loading state.
  final DriverDetailsStatus driverDetailsStatus;

  /// Whether the active trip can request an extension.
  final bool canRequestExtension;

  /// Whether a cancellation request is in progress.
  final bool isCancelling;

  /// Whether the last cancellation attempt failed.
  final bool cancelFailed;

  /// Whether the pickup location is currently being fetched from device GPS.
  final bool isPickupLocating;

  /// Whether fetching the pickup location failed.
  final bool isPickupLocationFailed;

  /// Preview route data - only populated when preview is available
  final HomeTripRoute? previewRoute;

  /// Preview estimate - only populated when preview is available
  final HomeTripEstimate? previewEstimate;

  /// Preview cancellation policy - only populated when preview is available
  final HomeTripCancellationPolicy? previewCancellationPolicy;

  /// Whether preview estimate is currently loading
  final bool isEstimating;

  /// Whether preview estimate fetch failed
  final bool previewEstimateFailed;

  /// Whether preview data comes from mock providers
  final bool isMockData;

  final int followModeRevision;
  final int mapRecenterRevision;

  bool get isRequesting => this is RequestSubmittingState;

  @override
  bool operator ==(Object other) {
    return other is TripUiState &&
        other.runtimeType == runtimeType &&
        other.activeTrip == activeTrip &&
        other.followModeRevision == followModeRevision &&
        other.mapRecenterRevision == mapRecenterRevision &&
        other.pickupLabel == pickupLabel &&
        other.destinationLabel == destinationLabel &&
        other.mapStatus == mapStatus &&
        other.mapFailureReason == mapFailureReason &&
        other.drivers == drivers &&
        other.driverProfile == driverProfile &&
        other.vehicle == vehicle &&
        other.driverDetailsStatus == driverDetailsStatus &&
        other.canRequestExtension == canRequestExtension &&
        other.isCancelling == isCancelling &&
        other.cancelFailed == cancelFailed &&
        other.isPickupLocating == isPickupLocating &&
        other.isPickupLocationFailed == isPickupLocationFailed &&
        other.previewRoute == previewRoute &&
        other.previewEstimate == previewEstimate &&
        other.previewCancellationPolicy == previewCancellationPolicy &&
        other.isEstimating == isEstimating &&
        other.previewEstimateFailed == previewEstimateFailed &&
        other.isMockData == isMockData;
  }

  @override
  int get hashCode => Object.hashAll([
    runtimeType,
    activeTrip,
    followModeRevision,
    mapRecenterRevision,
    pickupLabel,
    destinationLabel,
    mapStatus,
    mapFailureReason,
    drivers,
    driverProfile,
    vehicle,
    driverDetailsStatus,
    canRequestExtension,
    isCancelling,
    cancelFailed,
    isPickupLocating,
    isPickupLocationFailed,
    previewRoute,
    previewEstimate,
    previewCancellationPolicy,
    isEstimating,
    previewEstimateFailed,
    isMockData,
  ]);

  @override
  String toString() => name;
}

final class NoActiveTrip extends TripUiState {
  const NoActiveTrip({
    super.activeTrip,
    super.mapStatus,
    super.mapFailureReason,
    super.drivers,
    super.driverProfile,
    super.vehicle,
    super.driverDetailsStatus,
    super.canRequestExtension,
    super.isCancelling,
    super.cancelFailed,
    super.isPickupLocating,
    super.isPickupLocationFailed,
    super.pickupLabel,
    super.destinationLabel,
    super.followModeRevision,
    super.mapRecenterRevision,
  });

  @override
  String get name => 'noActiveTrip';
}

final class PickupSelectionState extends TripUiState {
  const PickupSelectionState({
    this.selectedPickup,
    this.selectedDestination,
    super.activeTrip,
    super.mapStatus,
    super.mapFailureReason,
    super.drivers,
    super.driverProfile,
    super.vehicle,
    super.driverDetailsStatus,
    super.canRequestExtension,
    super.isCancelling,
    super.cancelFailed,
    super.isPickupLocating,
    super.isPickupLocationFailed,
    super.pickupLabel,
    super.destinationLabel,
    super.previewRoute,
    super.previewEstimate,
    super.previewCancellationPolicy,
    super.isEstimating = false,
    super.previewEstimateFailed = false,
    super.isMockData = false,
    super.followModeRevision,
    super.mapRecenterRevision,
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
        other.activeTrip == activeTrip &&
        other.pickupLabel == pickupLabel &&
        other.destinationLabel == destinationLabel &&
        other.mapStatus == mapStatus &&
        other.mapFailureReason == mapFailureReason &&
        other.drivers == drivers &&
        other.driverProfile == driverProfile &&
        other.vehicle == vehicle &&
        other.driverDetailsStatus == driverDetailsStatus &&
        other.canRequestExtension == canRequestExtension &&
        other.isCancelling == isCancelling &&
        other.cancelFailed == cancelFailed &&
        other.isPickupLocating == isPickupLocating &&
        other.isPickupLocationFailed == isPickupLocationFailed &&
        other.previewRoute == previewRoute &&
        other.previewEstimate == previewEstimate &&
        other.previewCancellationPolicy == previewCancellationPolicy &&
        other.isEstimating == isEstimating &&
        other.previewEstimateFailed == previewEstimateFailed &&
        other.isMockData == isMockData &&
        other.followModeRevision == followModeRevision &&
        other.mapRecenterRevision == mapRecenterRevision;
  }

  @override
  int get hashCode => Object.hashAll([
    selectedPickup,
    selectedDestination,
    activeTrip,
    pickupLabel,
    destinationLabel,
    mapStatus,
    mapFailureReason,
    drivers,
    driverProfile,
    vehicle,
    driverDetailsStatus,
    canRequestExtension,
    isCancelling,
    cancelFailed,
    isPickupLocating,
    isPickupLocationFailed,
    previewRoute,
    previewEstimate,
    previewCancellationPolicy,
    isEstimating,
    previewEstimateFailed,
    isMockData,
    followModeRevision,
    mapRecenterRevision,
  ]);
}

final class DestinationSelectionState extends TripUiState {
  const DestinationSelectionState({
    this.selectedPickup,
    this.selectedDestination,
    super.activeTrip,
    super.mapStatus,
    super.mapFailureReason,
    super.drivers,
    super.driverProfile,
    super.vehicle,
    super.driverDetailsStatus,
    super.canRequestExtension,
    super.isCancelling,
    super.cancelFailed,
    super.isPickupLocating,
    super.isPickupLocationFailed,
    super.pickupLabel,
    super.destinationLabel,
    super.previewRoute,
    super.previewEstimate,
    super.previewCancellationPolicy,
    super.isEstimating = false,
    super.previewEstimateFailed = false,
    super.isMockData = false,
    super.followModeRevision,
    super.mapRecenterRevision,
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
        other.activeTrip == activeTrip &&
        other.pickupLabel == pickupLabel &&
        other.destinationLabel == destinationLabel &&
        other.mapStatus == mapStatus &&
        other.mapFailureReason == mapFailureReason &&
        other.drivers == drivers &&
        other.driverProfile == driverProfile &&
        other.vehicle == vehicle &&
        other.driverDetailsStatus == driverDetailsStatus &&
        other.canRequestExtension == canRequestExtension &&
        other.isCancelling == isCancelling &&
        other.cancelFailed == cancelFailed &&
        other.isPickupLocating == isPickupLocating &&
        other.isPickupLocationFailed == isPickupLocationFailed &&
        other.previewRoute == previewRoute &&
        other.previewEstimate == previewEstimate &&
        other.previewCancellationPolicy == previewCancellationPolicy &&
        other.isEstimating == isEstimating &&
        other.previewEstimateFailed == previewEstimateFailed &&
        other.isMockData == isMockData &&
        other.followModeRevision == followModeRevision &&
        other.mapRecenterRevision == mapRecenterRevision;
  }

  @override
  int get hashCode => Object.hashAll([
    selectedPickup,
    selectedDestination,
    activeTrip,
    pickupLabel,
    destinationLabel,
    mapStatus,
    mapFailureReason,
    drivers,
    driverProfile,
    vehicle,
    driverDetailsStatus,
    canRequestExtension,
    isCancelling,
    cancelFailed,
    isPickupLocating,
    isPickupLocationFailed,
    previewRoute,
    previewEstimate,
    previewCancellationPolicy,
    isEstimating,
    previewEstimateFailed,
    isMockData,
    followModeRevision,
    mapRecenterRevision,
  ]);
}

final class TripPreviewState extends TripUiState {
  const TripPreviewState({
    required this.selectedPickup,
    required this.selectedDestination,
    super.activeTrip,
    super.mapStatus,
    super.mapFailureReason,
    super.drivers,
    super.driverProfile,
    super.vehicle,
    super.driverDetailsStatus,
    super.canRequestExtension,
    super.isCancelling,
    super.cancelFailed,
    super.isPickupLocating,
    super.isPickupLocationFailed,
    super.pickupLabel,
    super.destinationLabel,
    super.previewRoute,
    super.previewEstimate,
    super.previewCancellationPolicy,
    super.isEstimating = false,
    super.previewEstimateFailed = false,
    super.isMockData = false,
    super.followModeRevision,
    super.mapRecenterRevision,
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
        other.activeTrip == activeTrip &&
        other.pickupLabel == pickupLabel &&
        other.destinationLabel == destinationLabel &&
        other.mapStatus == mapStatus &&
        other.mapFailureReason == mapFailureReason &&
        other.drivers == drivers &&
        other.driverProfile == driverProfile &&
        other.vehicle == vehicle &&
        other.driverDetailsStatus == driverDetailsStatus &&
        other.canRequestExtension == canRequestExtension &&
        other.isCancelling == isCancelling &&
        other.cancelFailed == cancelFailed &&
        other.isPickupLocating == isPickupLocating &&
        other.isPickupLocationFailed == isPickupLocationFailed &&
        other.previewRoute == previewRoute &&
        other.previewEstimate == previewEstimate &&
        other.previewCancellationPolicy == previewCancellationPolicy &&
        other.isEstimating == isEstimating &&
        other.previewEstimateFailed == previewEstimateFailed &&
        other.isMockData == isMockData &&
        other.followModeRevision == followModeRevision &&
        other.mapRecenterRevision == mapRecenterRevision;
  }

  @override
  int get hashCode => Object.hashAll([
    selectedPickup,
    selectedDestination,
    activeTrip,
    pickupLabel,
    destinationLabel,
    mapStatus,
    mapFailureReason,
    drivers,
    driverProfile,
    vehicle,
    driverDetailsStatus,
    canRequestExtension,
    isCancelling,
    cancelFailed,
    isPickupLocating,
    isPickupLocationFailed,
    previewRoute,
    previewEstimate,
    previewCancellationPolicy,
    isEstimating,
    previewEstimateFailed,
    isMockData,
    followModeRevision,
    mapRecenterRevision,
  ]);
}

final class RequestSubmittingState extends TripUiState {
  const RequestSubmittingState({
    required this.selectedPickup,
    required this.selectedDestination,
    super.activeTrip,
    super.mapStatus,
    super.mapFailureReason,
    super.drivers,
    super.driverProfile,
    super.vehicle,
    super.driverDetailsStatus,
    super.canRequestExtension,
    super.isCancelling,
    super.cancelFailed,
    super.isPickupLocating,
    super.isPickupLocationFailed,
    super.pickupLabel,
    super.destinationLabel,
    super.previewRoute,
    super.previewEstimate,
    super.previewCancellationPolicy,
    super.isEstimating = false,
    super.previewEstimateFailed = false,
    super.isMockData = false,
    super.followModeRevision,
    super.mapRecenterRevision,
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
        other.activeTrip == activeTrip &&
        other.pickupLabel == pickupLabel &&
        other.destinationLabel == destinationLabel &&
        other.mapStatus == mapStatus &&
        other.mapFailureReason == mapFailureReason &&
        other.drivers == drivers &&
        other.driverProfile == driverProfile &&
        other.vehicle == vehicle &&
        other.driverDetailsStatus == driverDetailsStatus &&
        other.canRequestExtension == canRequestExtension &&
        other.isCancelling == isCancelling &&
        other.cancelFailed == cancelFailed &&
        other.isPickupLocating == isPickupLocating &&
        other.isPickupLocationFailed == isPickupLocationFailed &&
        other.previewRoute == previewRoute &&
        other.previewEstimate == previewEstimate &&
        other.previewCancellationPolicy == previewCancellationPolicy &&
        other.isEstimating == isEstimating &&
        other.previewEstimateFailed == previewEstimateFailed &&
        other.isMockData == isMockData &&
        other.followModeRevision == followModeRevision &&
        other.mapRecenterRevision == mapRecenterRevision;
  }

  @override
  int get hashCode => Object.hashAll([
    selectedPickup,
    selectedDestination,
    activeTrip,
    pickupLabel,
    destinationLabel,
    mapStatus,
    mapFailureReason,
    drivers,
    driverProfile,
    vehicle,
    driverDetailsStatus,
    canRequestExtension,
    isCancelling,
    cancelFailed,
    isPickupLocating,
    isPickupLocationFailed,
    previewRoute,
    previewEstimate,
    previewCancellationPolicy,
    isEstimating,
    previewEstimateFailed,
    isMockData,
    followModeRevision,
    mapRecenterRevision,
  ]);
}

final class MatchingSearchingState extends TripUiState {
  const MatchingSearchingState({
    super.activeTrip,
    super.mapStatus,
    super.mapFailureReason,
    super.drivers,
    super.driverProfile,
    super.vehicle,
    super.driverDetailsStatus,
    super.canRequestExtension,
    super.isCancelling,
    super.cancelFailed,
    super.isPickupLocating,
    super.isPickupLocationFailed,
    super.pickupLabel,
    super.destinationLabel,
    super.followModeRevision,
    super.mapRecenterRevision,
  });

  @override
  String get name => 'matchingSearching';
}

final class AssignedPendingState extends TripUiState {
  const AssignedPendingState({
    super.activeTrip,
    super.mapStatus,
    super.mapFailureReason,
    super.drivers,
    super.driverProfile,
    super.vehicle,
    super.driverDetailsStatus,
    super.canRequestExtension,
    super.isCancelling,
    super.cancelFailed,
    super.isPickupLocating,
    super.isPickupLocationFailed,
    super.pickupLabel,
    super.destinationLabel,
    super.followModeRevision,
    super.mapRecenterRevision,
  });

  @override
  String get name => 'assignedPending';
}

final class DriverEnRouteState extends TripUiState {
  const DriverEnRouteState({
    super.activeTrip,
    super.mapStatus,
    super.mapFailureReason,
    super.drivers,
    super.driverProfile,
    super.vehicle,
    super.driverDetailsStatus,
    super.canRequestExtension,
    super.isCancelling,
    super.cancelFailed,
    super.isPickupLocating,
    super.isPickupLocationFailed,
    super.pickupLabel,
    super.destinationLabel,
    super.followModeRevision,
    super.mapRecenterRevision,
  });

  @override
  String get name => 'driverEnRoute';
}

final class ArrivedAtPickupState extends TripUiState {
  const ArrivedAtPickupState({
    super.activeTrip,
    super.mapStatus,
    super.mapFailureReason,
    super.drivers,
    super.driverProfile,
    super.vehicle,
    super.driverDetailsStatus,
    super.canRequestExtension,
    super.isCancelling,
    super.cancelFailed,
    super.isPickupLocating,
    super.isPickupLocationFailed,
    super.pickupLabel,
    super.destinationLabel,
    super.followModeRevision,
    super.mapRecenterRevision,
  });

  @override
  String get name => 'arrivedAtPickup';
}

final class InTripState extends TripUiState {
  const InTripState({
    super.activeTrip,
    super.mapStatus,
    super.mapFailureReason,
    super.drivers,
    super.driverProfile,
    super.vehicle,
    super.driverDetailsStatus,
    super.canRequestExtension,
    super.isCancelling,
    super.cancelFailed,
    super.isPickupLocating,
    super.isPickupLocationFailed,
    super.pickupLabel,
    super.destinationLabel,
    super.followModeRevision,
    super.mapRecenterRevision,
  });

  @override
  String get name => 'inTrip';
}

final class ArrivedDestinationState extends TripUiState {
  const ArrivedDestinationState({
    super.activeTrip,
    super.mapStatus,
    super.mapFailureReason,
    super.drivers,
    super.driverProfile,
    super.vehicle,
    super.driverDetailsStatus,
    super.canRequestExtension,
    super.isCancelling,
    super.cancelFailed,
    super.isPickupLocating,
    super.isPickupLocationFailed,
    super.pickupLabel,
    super.destinationLabel,
    super.followModeRevision,
    super.mapRecenterRevision,
  });

  @override
  String get name => 'arrivedDestination';
}

final class FinalizationWindowState extends TripUiState {
  const FinalizationWindowState({
    super.activeTrip,
    super.mapStatus,
    super.mapFailureReason,
    super.drivers,
    super.driverProfile,
    super.vehicle,
    super.driverDetailsStatus,
    super.canRequestExtension,
    super.isCancelling,
    super.cancelFailed,
    super.isPickupLocating,
    super.isPickupLocationFailed,
    super.pickupLabel,
    super.destinationLabel,
    super.followModeRevision,
    super.mapRecenterRevision,
  });

  @override
  String get name => 'finalizationWindow';
}

final class CompletedReceiptState extends TripUiState {
  const CompletedReceiptState({
    super.activeTrip,
    super.mapStatus,
    super.mapFailureReason,
    super.drivers,
    super.driverProfile,
    super.vehicle,
    super.driverDetailsStatus,
    super.canRequestExtension,
    super.isCancelling,
    super.cancelFailed,
    super.isPickupLocating,
    super.isPickupLocationFailed,
    super.pickupLabel,
    super.destinationLabel,
    super.followModeRevision,
    super.mapRecenterRevision,
  });

  @override
  String get name => 'completedReceipt';
}

final class CanceledState extends TripUiState {
  const CanceledState({
    super.activeTrip,
    super.mapStatus,
    super.mapFailureReason,
    super.drivers,
    super.driverProfile,
    super.vehicle,
    super.driverDetailsStatus,
    super.canRequestExtension,
    super.isCancelling,
    super.cancelFailed,
    super.isPickupLocating,
    super.isPickupLocationFailed,
    super.pickupLabel,
    super.destinationLabel,
    super.followModeRevision,
    super.mapRecenterRevision,
  });

  @override
  String get name => 'canceled';
}

final class DriverCanceledState extends TripUiState {
  const DriverCanceledState({
    super.activeTrip,
    super.mapStatus,
    super.mapFailureReason,
    super.drivers,
    super.driverProfile,
    super.vehicle,
    super.driverDetailsStatus,
    super.canRequestExtension,
    super.isCancelling,
    super.cancelFailed,
    super.isPickupLocating,
    super.isPickupLocationFailed,
    super.pickupLabel,
    super.destinationLabel,
    super.followModeRevision,
    super.mapRecenterRevision,
  });

  @override
  String get name => 'driverCanceled';
}

final class MatchFailedState extends TripUiState {
  const MatchFailedState({
    super.activeTrip,
    super.mapStatus,
    super.mapFailureReason,
    super.drivers,
    super.driverProfile,
    super.vehicle,
    super.driverDetailsStatus,
    super.canRequestExtension,
    super.isCancelling,
    super.cancelFailed,
    super.isPickupLocating,
    super.isPickupLocationFailed,
    super.pickupLabel,
    super.destinationLabel,
    super.followModeRevision,
    super.mapRecenterRevision,
  });

  @override
  String get name => 'matchFailed';
}

final class RecoveryRequiredState extends TripUiState {
  const RecoveryRequiredState({
    super.activeTrip,
    super.mapStatus,
    super.mapFailureReason,
    super.drivers,
    super.driverProfile,
    super.vehicle,
    super.driverDetailsStatus,
    super.canRequestExtension,
    super.isCancelling,
    super.cancelFailed,
    super.isPickupLocating,
    super.isPickupLocationFailed,
    super.pickupLabel,
    super.destinationLabel,
    super.followModeRevision,
    super.mapRecenterRevision,
  });

  @override
  String get name => 'recoveryRequired';
}
