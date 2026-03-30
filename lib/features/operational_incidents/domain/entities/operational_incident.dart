import 'operational_distance_evidence.dart';
import 'operational_location_sample.dart';
import 'operational_monitoring_enums.dart';

class OperationalIncident {
  const OperationalIncident({
    required this.id,
    required this.operationalWindowId,
    required this.operationalWindowType,
    required this.driverId,
    required this.incidentType,
    required this.status,
    required this.currentState,
    required this.startedAt,
    required this.originCoordinates,
    required this.latestCoordinates,
    required this.actualPathSamples,
    this.driverName,
    this.vehicleId,
    this.vehiclePlate,
    this.tripId,
    this.subreason,
    this.resolvedAt,
    this.resolutionSource,
    this.resolutionReason,
    this.expectedPolyline,
    this.tripEvidence = const OperationalDistanceEvidence(),
    this.postDropoffEvidence = const OperationalDistanceEvidence(),
    this.noTripEvidence = const OperationalDistanceEvidence(),
    this.totalEvidence = const OperationalDistanceEvidence(),
    this.tripStartedAt,
    this.dropoffAt,
    this.postDropoffWindowStartedAt,
    this.baseArrivedAt,
    this.nextAssignmentAt,
    this.offDutyAt,
    this.reviewNote,
    this.updatedAt,
  });

  final String id;
  final String operationalWindowId;
  final OperationalWindowType operationalWindowType;
  final String driverId;
  final String? driverName;
  final String? vehicleId;
  final String? vehiclePlate;
  final String? tripId;
  final OperationalIncidentType incidentType;
  final String? subreason;
  final OperationalIncidentStatus status;
  final DateTime startedAt;
  final DateTime? resolvedAt;
  final String? resolutionSource;
  final String? resolutionReason;
  final OperationalState currentState;
  final OperationalLocationSample originCoordinates;
  final OperationalLocationSample latestCoordinates;
  final String? expectedPolyline;
  final List<OperationalLocationSample> actualPathSamples;
  final OperationalDistanceEvidence tripEvidence;
  final OperationalDistanceEvidence postDropoffEvidence;
  final OperationalDistanceEvidence noTripEvidence;
  final OperationalDistanceEvidence totalEvidence;
  final DateTime? tripStartedAt;
  final DateTime? dropoffAt;
  final DateTime? postDropoffWindowStartedAt;
  final DateTime? baseArrivedAt;
  final DateTime? nextAssignmentAt;
  final DateTime? offDutyAt;
  final String? reviewNote;
  final DateTime? updatedAt;

  bool get isResolved => resolvedAt != null;
}
