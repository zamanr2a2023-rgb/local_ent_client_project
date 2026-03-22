import 'operational_location_sample.dart';
import 'operational_monitoring_enums.dart';

class OperationalRepositionCandidate {
  const OperationalRepositionCandidate({
    required this.driverId,
    required this.operationalWindowId,
    required this.operationalWindowType,
    required this.currentState,
    this.driverName,
    this.vehicleId,
    this.vehiclePlate,
    this.tripId,
    this.linkedTripId,
    this.latestLocation,
    this.lastProcessedRtdbTimestamp,
  });

  final String driverId;
  final String operationalWindowId;
  final OperationalWindowType operationalWindowType;
  final OperationalState currentState;
  final String? driverName;
  final String? vehicleId;
  final String? vehiclePlate;
  final String? tripId;
  final String? linkedTripId;
  final OperationalLocationSample? latestLocation;
  final DateTime? lastProcessedRtdbTimestamp;
}
