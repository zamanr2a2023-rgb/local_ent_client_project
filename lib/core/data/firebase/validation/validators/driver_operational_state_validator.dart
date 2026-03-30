import '../firestore_collection_validator.dart';
import '../firestore_validation_builder.dart';
import '../firestore_validation_result.dart';
import '../firestore_write_action.dart';
import 'operational_monitoring_validator_helpers.dart';

class DriverOperationalStateValidator implements FirestoreCollectionValidator {
  @override
  String get collectionKey => 'driverOperationalStates';

  @override
  FirestoreValidationResult validateRead(
    String path,
    Map<String, dynamic> data,
  ) {
    final builder = FirestoreValidationBuilder(
      path: path,
      collectionKey: collectionKey,
      mode: FirestoreValidationMode.read,
    );
    builder.requireNonEmptyString(data, 'driverId');
    builder.requireNonEmptyString(data, 'currentState');
    builder.optionalNonEmptyString(data, 'driverName');
    builder.optionalNonEmptyString(data, 'vehicleId');
    builder.optionalNonEmptyString(data, 'vehiclePlate');
    builder.optionalNonEmptyString(data, 'tripId');
    builder.optionalNonEmptyString(data, 'linkedTripId');
    builder.optionalNonEmptyString(data, 'operationalWindowId');
    builder.optionalNonEmptyString(data, 'operationalWindowType');
    builder.optionalBool(data, 'monitoringSuppressed');
    builder.optionalNonEmptyString(data, 'suppressionReason');
    validateOperationalLocation(builder, data, 'latestLocation');
    builder.optionalTimestamp(data, 'lastProcessedRtdbTimestamp');
    builder.optionalNonEmptyString(data, 'currentOpenIncidentId');
    validateOperationalApprovalSummary(builder, data, 'activeApprovalSummary');
    validateOperationalExpectedRoute(builder, data, 'cachedExpectedRoute');
    validateOperationalReplaySamples(builder, data, 'replaySamples');
    builder.optionalNum(data, 'actualWindowDistanceKm');
    builder.optionalTimestamp(data, 'windowStartedAt');
    validateOperationalLocation(builder, data, 'windowAnchorLocation');
    validateOperationalLocation(builder, data, 'dropoffLocation');
    builder.optionalTimestamp(data, 'dropoffAt');
    builder.optionalTimestamp(data, 'graceEndsAt');
    builder.optionalNum(data, 'lastDistanceToTripDestinationMeters');
    builder.optionalNum(data, 'lastDistanceToBaseMeters');
    builder.optionalTimestamp(data, 'nonCompliantSinceAt');
    builder.optionalTimestamp(data, 'compliantSinceAt');
    builder.requireTimestamp(data, 'updatedAt');
    return builder.build();
  }

  @override
  FirestoreValidationResult validateWrite(
    String path,
    Map<String, dynamic> data,
    FirestoreWriteAction action,
  ) {
    final builder = FirestoreValidationBuilder(
      path: path,
      collectionKey: collectionKey,
      mode: FirestoreValidationMode.write,
    );
    if (action == FirestoreWriteAction.create) {
      builder.requireNonEmptyString(data, 'driverId');
      builder.requireNonEmptyString(data, 'currentState');
      builder.requireTimestamp(data, 'updatedAt');
    }
    builder.optionalNonEmptyString(data, 'driverId');
    builder.optionalNonEmptyString(data, 'currentState');
    builder.optionalNonEmptyString(data, 'driverName');
    builder.optionalString(data, 'vehicleId', allowFieldValue: true);
    builder.optionalNonEmptyString(data, 'vehiclePlate');
    builder.optionalString(data, 'tripId', allowFieldValue: true);
    builder.optionalString(data, 'linkedTripId', allowFieldValue: true);
    builder.optionalString(
      data,
      'operationalWindowId',
      allowFieldValue: true,
    );
    builder.optionalString(
      data,
      'operationalWindowType',
      allowFieldValue: true,
    );
    builder.optionalBool(data, 'monitoringSuppressed', allowFieldValue: true);
    builder.optionalString(
      data,
      'suppressionReason',
      allowFieldValue: true,
    );
    validateOperationalLocation(builder, data, 'latestLocation');
    builder.optionalTimestamp(data, 'lastProcessedRtdbTimestamp');
    builder.optionalString(
      data,
      'currentOpenIncidentId',
      allowFieldValue: true,
    );
    validateOperationalApprovalSummary(builder, data, 'activeApprovalSummary');
    validateOperationalExpectedRoute(builder, data, 'cachedExpectedRoute');
    validateOperationalReplaySamples(builder, data, 'replaySamples');
    builder.optionalNum(data, 'actualWindowDistanceKm', allowFieldValue: true);
    builder.optionalTimestamp(data, 'windowStartedAt');
    validateOperationalLocation(builder, data, 'windowAnchorLocation');
    validateOperationalLocation(builder, data, 'dropoffLocation');
    builder.optionalTimestamp(data, 'dropoffAt');
    builder.optionalTimestamp(data, 'graceEndsAt');
    builder.optionalNum(
      data,
      'lastDistanceToTripDestinationMeters',
      allowFieldValue: true,
    );
    builder.optionalNum(
      data,
      'lastDistanceToBaseMeters',
      allowFieldValue: true,
    );
    builder.optionalTimestamp(data, 'nonCompliantSinceAt');
    builder.optionalTimestamp(data, 'compliantSinceAt');
    builder.optionalTimestamp(data, 'updatedAt');
    return builder.build();
  }
}
