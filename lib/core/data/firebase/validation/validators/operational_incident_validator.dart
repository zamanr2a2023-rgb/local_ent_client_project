import '../firestore_collection_validator.dart';
import '../firestore_validation_builder.dart';
import '../firestore_validation_result.dart';
import '../firestore_write_action.dart';
import 'operational_monitoring_validator_helpers.dart';

class OperationalIncidentValidator implements FirestoreCollectionValidator {
  @override
  String get collectionKey => 'operationalIncidents';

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
    builder.requireNonEmptyString(data, 'operationalWindowId');
    builder.requireNonEmptyString(data, 'operationalWindowType');
    builder.requireNonEmptyString(data, 'driverId');
    builder.requireNonEmptyString(data, 'incidentType');
    builder.requireNonEmptyString(data, 'status');
    builder.requireNonEmptyString(data, 'currentState');
    builder.requireTimestamp(data, 'startedAt');
    validateOperationalLocation(
      builder,
      data,
      'originCoordinates',
      required: true,
    );
    validateOperationalLocation(
      builder,
      data,
      'latestCoordinates',
      required: true,
    );
    validateOperationalReplaySamples(builder, data, 'actualPathSamples');
    builder.optionalNonEmptyString(data, 'driverName');
    builder.optionalNonEmptyString(data, 'vehicleId');
    builder.optionalNonEmptyString(data, 'vehiclePlate');
    builder.optionalNonEmptyString(data, 'tripId');
    builder.optionalNonEmptyString(data, 'subreason');
    builder.optionalTimestamp(data, 'resolvedAt');
    builder.optionalNonEmptyString(data, 'resolutionSource');
    builder.optionalNonEmptyString(data, 'resolutionReason');
    builder.optionalNonEmptyString(data, 'expectedPolyline');
    validateOperationalDistanceMetrics(builder, data, <String>[
      'expectedTripDistanceKm',
      'actualTripDistanceKm',
      'tripDistanceVarianceKm',
      'tripDistanceVariancePct',
      'expectedPostDropoffDistanceKm',
      'actualPostDropoffDistanceKm',
      'postDropoffVarianceKm',
      'postDropoffVariancePct',
      'expectedNoTripDistanceKm',
      'actualNoTripDistanceKm',
      'noTripVarianceKm',
      'noTripVariancePct',
      'totalExpectedDistanceKm',
      'totalActualDistanceKm',
      'totalVarianceKm',
      'totalVariancePct',
    ]);
    builder.optionalTimestamp(data, 'tripStartedAt');
    builder.optionalTimestamp(data, 'dropoffAt');
    builder.optionalTimestamp(data, 'postDropoffWindowStartedAt');
    builder.optionalTimestamp(data, 'baseArrivedAt');
    builder.optionalTimestamp(data, 'nextAssignmentAt');
    builder.optionalTimestamp(data, 'offDutyAt');
    builder.optionalNonEmptyString(data, 'reviewNote');
    builder.optionalTimestamp(data, 'clearanceCandidateStartedAt');
    builder.optionalTimestamp(data, 'retentionExpiresAt');
    builder.requireTimestamp(data, 'createdAt');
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
      builder.requireNonEmptyString(data, 'operationalWindowId');
      builder.requireNonEmptyString(data, 'operationalWindowType');
      builder.requireNonEmptyString(data, 'driverId');
      builder.requireNonEmptyString(data, 'incidentType');
      builder.requireNonEmptyString(data, 'status');
      builder.requireNonEmptyString(data, 'currentState');
      builder.requireTimestamp(data, 'startedAt');
      builder.requireMap(data, 'originCoordinates');
      builder.requireMap(data, 'latestCoordinates');
      builder.requireTimestamp(data, 'createdAt');
      builder.requireTimestamp(data, 'updatedAt');
    }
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
    builder.optionalString(data, 'driverId', allowFieldValue: true);
    builder.optionalNonEmptyString(data, 'driverName');
    builder.optionalString(data, 'vehicleId', allowFieldValue: true);
    builder.optionalNonEmptyString(data, 'vehiclePlate');
    builder.optionalString(data, 'tripId', allowFieldValue: true);
    builder.optionalString(data, 'incidentType', allowFieldValue: true);
    builder.optionalString(data, 'subreason', allowFieldValue: true);
    builder.optionalString(data, 'status', allowFieldValue: true);
    builder.optionalTimestamp(data, 'startedAt');
    builder.optionalTimestamp(data, 'resolvedAt');
    builder.optionalString(
      data,
      'resolutionSource',
      allowFieldValue: true,
    );
    builder.optionalString(
      data,
      'resolutionReason',
      allowFieldValue: true,
    );
    builder.optionalString(data, 'currentState', allowFieldValue: true);
    validateOperationalLocation(builder, data, 'originCoordinates');
    validateOperationalLocation(builder, data, 'latestCoordinates');
    builder.optionalString(
      data,
      'expectedPolyline',
      allowFieldValue: true,
    );
    validateOperationalReplaySamples(builder, data, 'actualPathSamples');
    validateOperationalDistanceMetrics(builder, data, <String>[
      'expectedTripDistanceKm',
      'actualTripDistanceKm',
      'tripDistanceVarianceKm',
      'tripDistanceVariancePct',
      'expectedPostDropoffDistanceKm',
      'actualPostDropoffDistanceKm',
      'postDropoffVarianceKm',
      'postDropoffVariancePct',
      'expectedNoTripDistanceKm',
      'actualNoTripDistanceKm',
      'noTripVarianceKm',
      'noTripVariancePct',
      'totalExpectedDistanceKm',
      'totalActualDistanceKm',
      'totalVarianceKm',
      'totalVariancePct',
    ]);
    builder.optionalTimestamp(data, 'tripStartedAt');
    builder.optionalTimestamp(data, 'dropoffAt');
    builder.optionalTimestamp(data, 'postDropoffWindowStartedAt');
    builder.optionalTimestamp(data, 'baseArrivedAt');
    builder.optionalTimestamp(data, 'nextAssignmentAt');
    builder.optionalTimestamp(data, 'offDutyAt');
    builder.optionalString(data, 'reviewNote', allowFieldValue: true);
    builder.optionalTimestamp(data, 'clearanceCandidateStartedAt');
    builder.optionalTimestamp(data, 'retentionExpiresAt');
    builder.optionalTimestamp(data, 'createdAt');
    builder.optionalTimestamp(data, 'updatedAt');
    return builder.build();
  }
}
