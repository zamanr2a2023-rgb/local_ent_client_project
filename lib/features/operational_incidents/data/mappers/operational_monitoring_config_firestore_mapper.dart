import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/operational_monitoring_config.dart';

class OperationalMonitoringConfigFirestoreMapper {
  const OperationalMonitoringConfigFirestoreMapper();

  OperationalMonitoringConfig fromJson(Map<String, dynamic> json) {
    final serviceGeofences = json['serviceGeofences'];
    return OperationalMonitoringConfig(
      enabled: json['enabled'] == true,
      dropoffWaitingRadiusMeters: _readNumber(
        json['dropoffWaitingRadiusMeters'],
      ),
      postDropoffGracePeriodMinutes: _readNumber(
        json['postDropoffGracePeriodMinutes'],
      ),
      routeDeviationCorridorMeters: _readNumber(
        json['routeDeviationCorridorMeters'],
      ),
      sustainedDeviationThresholdSeconds: _readNumber(
        json['sustainedDeviationThresholdSeconds'],
      ),
      activeTripVarianceToleranceKm: _readNumber(
        json['activeTripVarianceToleranceKm'],
      ),
      activeTripVarianceTolerancePct: _readNumber(
        json['activeTripVarianceTolerancePct'],
      ),
      postDropoffLocalMovementAllowanceKm: _readNumber(
        json['postDropoffLocalMovementAllowanceKm'],
      ),
      postDropoffVarianceToleranceKm: _readNumber(
        json['postDropoffVarianceToleranceKm'],
      ),
      postDropoffVarianceTolerancePct: _readNumber(
        json['postDropoffVarianceTolerancePct'],
      ),
      noTripLocalMovementAllowanceKm: _readNumber(
        json['noTripLocalMovementAllowanceKm'],
      ),
      noTripMovementGracePeriodMinutes: _readNumber(
        json['noTripMovementGracePeriodMinutes'],
      ),
      nextAssignmentSuppressionLookaheadMinutes: _readNumber(
        json['nextAssignmentSuppressionLookaheadMinutes'],
      ),
      staleTelemetryThresholdSeconds: _readNumber(
        json['staleTelemetryThresholdSeconds'],
      ),
      incidentClearanceThresholdSeconds: _readNumber(
        json['incidentClearanceThresholdSeconds'],
      ),
      replaySampleMinDistanceMeters: _readNumber(
        json['replaySampleMinDistanceMeters'],
      ),
      replaySampleMinIntervalSeconds: _readNumber(
        json['replaySampleMinIntervalSeconds'],
      ),
      approvalDestinationArrivalRadiusMeters: _readNumber(
        json['approvalDestinationArrivalRadiusMeters'],
      ),
      hasBaseGeofence: json['baseGeofence'] is Map,
      serviceGeofenceCount: serviceGeofences is List
          ? serviceGeofences.length
          : 0,
      updatedAt: _mapTimestamp(json['updatedAt']),
      updatedBy: (json['updatedBy'] as String?)?.trim(),
    );
  }

  Map<String, dynamic> toCreateJson(OperationalMonitoringConfigDraft draft) {
    return <String, dynamic>{
      'enabled': draft.enabled,
      'dropoffWaitingRadiusMeters': draft.dropoffWaitingRadiusMeters,
      'postDropoffGracePeriodMinutes': draft.postDropoffGracePeriodMinutes,
      'routeDeviationCorridorMeters': draft.routeDeviationCorridorMeters,
      'sustainedDeviationThresholdSeconds':
          draft.sustainedDeviationThresholdSeconds,
      'activeTripVarianceToleranceKm': draft.activeTripVarianceToleranceKm,
      'activeTripVarianceTolerancePct': draft.activeTripVarianceTolerancePct,
      'postDropoffLocalMovementAllowanceKm':
          draft.postDropoffLocalMovementAllowanceKm,
      'postDropoffVarianceToleranceKm': draft.postDropoffVarianceToleranceKm,
      'postDropoffVarianceTolerancePct': draft.postDropoffVarianceTolerancePct,
      'noTripLocalMovementAllowanceKm': draft.noTripLocalMovementAllowanceKm,
      'noTripMovementGracePeriodMinutes':
          draft.noTripMovementGracePeriodMinutes,
      'nextAssignmentSuppressionLookaheadMinutes':
          draft.nextAssignmentSuppressionLookaheadMinutes,
      'staleTelemetryThresholdSeconds': draft.staleTelemetryThresholdSeconds,
      'incidentClearanceThresholdSeconds':
          draft.incidentClearanceThresholdSeconds,
      'replaySampleMinDistanceMeters': draft.replaySampleMinDistanceMeters,
      'replaySampleMinIntervalSeconds': draft.replaySampleMinIntervalSeconds,
      'approvalDestinationArrivalRadiusMeters':
          draft.approvalDestinationArrivalRadiusMeters,
      'updatedAt': FieldValue.serverTimestamp(),
      'updatedBy': draft.updatedBy.trim(),
    };
  }

  double _readNumber(Object? value) {
    if (value is num) {
      return value.toDouble();
    }
    return 0;
  }

  DateTime? _mapTimestamp(Object? value) {
    if (value is Timestamp) {
      return value.toDate();
    }
    if (value is DateTime) {
      return value;
    }
    return null;
  }
}
