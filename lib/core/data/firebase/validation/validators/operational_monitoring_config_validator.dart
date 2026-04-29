import '../firestore_collection_validator.dart';
import '../firestore_validation_builder.dart';
import '../firestore_validation_result.dart';
import '../firestore_write_action.dart';
import 'operational_monitoring_validator_helpers.dart';

class OperationalMonitoringConfigValidator
    implements FirestoreCollectionValidator {
  static const String _pathSuffix = 'config/operations_monitoring';

  @override
  String get collectionKey => 'config';

  bool _supportsPath(String path) => path.endsWith(_pathSuffix);

  @override
  FirestoreValidationResult validateRead(
    String path,
    Map<String, dynamic> data,
  ) {
    if (!_supportsPath(path)) {
      return FirestoreValidationResult.valid();
    }
    final builder = FirestoreValidationBuilder(
      path: path,
      collectionKey: collectionKey,
      mode: FirestoreValidationMode.read,
    );
    validateOperationalCircularGeofence(builder, data, 'baseGeofence');
    final serviceGeofences = builder.optionalList(data, 'serviceGeofences');
    if (serviceGeofences != null) {
      for (final item in serviceGeofences) {
        if (item is! Map) {
          builder.warn('serviceGeofences deve conter mapas.');
          continue;
        }
        validateOperationalCircularGeofence(
          builder,
          <String, dynamic>{'geofence': Map<String, dynamic>.from(item)},
          'geofence',
        );
      }
    }
    builder.optionalBool(data, 'enabled');
    for (final key in <String>[
      'dropoffWaitingRadiusMeters',
      'postDropoffGracePeriodMinutes',
      'routeDeviationCorridorMeters',
      'sustainedDeviationThresholdSeconds',
      'activeTripVarianceToleranceKm',
      'activeTripVarianceTolerancePct',
      'postDropoffLocalMovementAllowanceKm',
      'postDropoffVarianceToleranceKm',
      'postDropoffVarianceTolerancePct',
      'noTripLocalMovementAllowanceKm',
      'noTripMovementGracePeriodMinutes',
      'nextAssignmentSuppressionLookaheadMinutes',
      'staleTelemetryThresholdSeconds',
      'incidentClearanceThresholdSeconds',
      'replaySampleMinDistanceMeters',
      'replaySampleMinIntervalSeconds',
      'approvalDestinationArrivalRadiusMeters',
    ]) {
      builder.optionalNum(data, key);
    }
    builder.optionalTimestamp(data, 'updatedAt');
    builder.optionalNonEmptyString(data, 'updatedBy');
    return builder.build();
  }

  @override
  FirestoreValidationResult validateWrite(
    String path,
    Map<String, dynamic> data,
    FirestoreWriteAction action,
  ) {
    if (!_supportsPath(path)) {
      return FirestoreValidationResult.valid();
    }
    final builder = FirestoreValidationBuilder(
      path: path,
      collectionKey: collectionKey,
      mode: FirestoreValidationMode.write,
    );
    if (action == FirestoreWriteAction.create) {
      builder.requireTimestamp(data, 'updatedAt');
    }
    validateOperationalCircularGeofence(builder, data, 'baseGeofence');
    final serviceGeofences = builder.optionalList(data, 'serviceGeofences');
    if (serviceGeofences != null) {
      for (final item in serviceGeofences) {
        if (item is! Map) {
          builder.warn('serviceGeofences deve conter mapas.');
          continue;
        }
        validateOperationalCircularGeofence(
          builder,
          <String, dynamic>{'geofence': Map<String, dynamic>.from(item)},
          'geofence',
        );
      }
    }
    builder.optionalBool(data, 'enabled');
    for (final key in <String>[
      'dropoffWaitingRadiusMeters',
      'postDropoffGracePeriodMinutes',
      'routeDeviationCorridorMeters',
      'sustainedDeviationThresholdSeconds',
      'activeTripVarianceToleranceKm',
      'activeTripVarianceTolerancePct',
      'postDropoffLocalMovementAllowanceKm',
      'postDropoffVarianceToleranceKm',
      'postDropoffVarianceTolerancePct',
      'noTripLocalMovementAllowanceKm',
      'noTripMovementGracePeriodMinutes',
      'nextAssignmentSuppressionLookaheadMinutes',
      'staleTelemetryThresholdSeconds',
      'incidentClearanceThresholdSeconds',
      'replaySampleMinDistanceMeters',
      'replaySampleMinIntervalSeconds',
      'approvalDestinationArrivalRadiusMeters',
    ]) {
      builder.optionalNum(data, key, allowFieldValue: true);
    }
    builder.optionalTimestamp(data, 'updatedAt');
    builder.optionalString(data, 'updatedBy', allowFieldValue: true);
    return builder.build();
  }
}
