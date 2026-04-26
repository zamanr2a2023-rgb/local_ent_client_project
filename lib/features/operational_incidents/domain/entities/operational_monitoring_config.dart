class OperationalMonitoringConfig {
  const OperationalMonitoringConfig({
    required this.enabled,
    required this.dropoffWaitingRadiusMeters,
    required this.postDropoffGracePeriodMinutes,
    required this.routeDeviationCorridorMeters,
    required this.sustainedDeviationThresholdSeconds,
    required this.activeTripVarianceToleranceKm,
    required this.activeTripVarianceTolerancePct,
    required this.postDropoffLocalMovementAllowanceKm,
    required this.postDropoffVarianceToleranceKm,
    required this.postDropoffVarianceTolerancePct,
    required this.noTripLocalMovementAllowanceKm,
    required this.noTripMovementGracePeriodMinutes,
    required this.nextAssignmentSuppressionLookaheadMinutes,
    required this.staleTelemetryThresholdSeconds,
    required this.incidentClearanceThresholdSeconds,
    required this.replaySampleMinDistanceMeters,
    required this.replaySampleMinIntervalSeconds,
    required this.approvalDestinationArrivalRadiusMeters,
    required this.hasBaseGeofence,
    required this.serviceGeofenceCount,
    this.updatedAt,
    this.updatedBy,
  });

  final bool enabled;
  final double dropoffWaitingRadiusMeters;
  final double postDropoffGracePeriodMinutes;
  final double routeDeviationCorridorMeters;
  final double sustainedDeviationThresholdSeconds;
  final double activeTripVarianceToleranceKm;
  final double activeTripVarianceTolerancePct;
  final double postDropoffLocalMovementAllowanceKm;
  final double postDropoffVarianceToleranceKm;
  final double postDropoffVarianceTolerancePct;
  final double noTripLocalMovementAllowanceKm;
  final double noTripMovementGracePeriodMinutes;
  final double nextAssignmentSuppressionLookaheadMinutes;
  final double staleTelemetryThresholdSeconds;
  final double incidentClearanceThresholdSeconds;
  final double replaySampleMinDistanceMeters;
  final double replaySampleMinIntervalSeconds;
  final double approvalDestinationArrivalRadiusMeters;
  final bool hasBaseGeofence;
  final int serviceGeofenceCount;
  final DateTime? updatedAt;
  final String? updatedBy;
}

class OperationalMonitoringConfigDraft {
  const OperationalMonitoringConfigDraft({
    required this.enabled,
    required this.dropoffWaitingRadiusMeters,
    required this.postDropoffGracePeriodMinutes,
    required this.routeDeviationCorridorMeters,
    required this.sustainedDeviationThresholdSeconds,
    required this.activeTripVarianceToleranceKm,
    required this.activeTripVarianceTolerancePct,
    required this.postDropoffLocalMovementAllowanceKm,
    required this.postDropoffVarianceToleranceKm,
    required this.postDropoffVarianceTolerancePct,
    required this.noTripLocalMovementAllowanceKm,
    required this.noTripMovementGracePeriodMinutes,
    required this.nextAssignmentSuppressionLookaheadMinutes,
    required this.staleTelemetryThresholdSeconds,
    required this.incidentClearanceThresholdSeconds,
    required this.replaySampleMinDistanceMeters,
    required this.replaySampleMinIntervalSeconds,
    required this.approvalDestinationArrivalRadiusMeters,
    required this.updatedBy,
  });

  final bool enabled;
  final double dropoffWaitingRadiusMeters;
  final double postDropoffGracePeriodMinutes;
  final double routeDeviationCorridorMeters;
  final double sustainedDeviationThresholdSeconds;
  final double activeTripVarianceToleranceKm;
  final double activeTripVarianceTolerancePct;
  final double postDropoffLocalMovementAllowanceKm;
  final double postDropoffVarianceToleranceKm;
  final double postDropoffVarianceTolerancePct;
  final double noTripLocalMovementAllowanceKm;
  final double noTripMovementGracePeriodMinutes;
  final double nextAssignmentSuppressionLookaheadMinutes;
  final double staleTelemetryThresholdSeconds;
  final double incidentClearanceThresholdSeconds;
  final double replaySampleMinDistanceMeters;
  final double replaySampleMinIntervalSeconds;
  final double approvalDestinationArrivalRadiusMeters;
  final String updatedBy;
}
