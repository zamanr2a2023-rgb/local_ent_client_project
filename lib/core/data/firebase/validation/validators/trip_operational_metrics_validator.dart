import '../firestore_collection_validator.dart';
import '../firestore_validation_builder.dart';
import '../firestore_validation_result.dart';
import '../firestore_write_action.dart';
import 'operational_monitoring_validator_helpers.dart';

class TripOperationalMetricsValidator implements FirestoreCollectionValidator {
  @override
  String get collectionKey => 'tripOperationalMetrics';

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
    builder.requireNonEmptyString(data, 'tripId');
    builder.optionalNonEmptyString(data, 'driverId');
    builder.optionalNonEmptyString(data, 'vehicleId');
    builder.optionalNonEmptyString(data, 'activeTripOperationalWindowId');
    builder.optionalNonEmptyString(data, 'postDropoffOperationalWindowId');
    builder.optionalNonEmptyString(data, 'latestNoTripOperationalWindowId');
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
    builder.optionalNonEmptyString(data, 'expectedTripPolyline');
    builder.optionalNonEmptyString(data, 'expectedPostDropoffPolyline');
    builder.optionalTimestamp(data, 'startedAt');
    builder.optionalTimestamp(data, 'arrivedDestinationAt');
    builder.optionalTimestamp(data, 'postDropoffWindowStartedAt');
    builder.optionalTimestamp(data, 'postDropoffWindowEndedAt');
    builder.optionalTimestamp(data, 'baseArrivedAt');
    builder.optionalTimestamp(data, 'nextAssignmentAt');
    builder.optionalTimestamp(data, 'offDutyAt');
    builder.optionalTimestamp(data, 'noTripWindowStartedAt');
    builder.optionalTimestamp(data, 'noTripWindowEndedAt');
    builder.optionalTimestamp(data, 'retentionExpiresAt');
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
      builder.requireNonEmptyString(data, 'tripId');
      builder.requireTimestamp(data, 'updatedAt');
    }
    builder.optionalNonEmptyString(data, 'tripId');
    builder.optionalString(data, 'driverId', allowFieldValue: true);
    builder.optionalString(data, 'vehicleId', allowFieldValue: true);
    builder.optionalString(
      data,
      'activeTripOperationalWindowId',
      allowFieldValue: true,
    );
    builder.optionalString(
      data,
      'postDropoffOperationalWindowId',
      allowFieldValue: true,
    );
    builder.optionalString(
      data,
      'latestNoTripOperationalWindowId',
      allowFieldValue: true,
    );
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
    builder.optionalString(
      data,
      'expectedTripPolyline',
      allowFieldValue: true,
    );
    builder.optionalString(
      data,
      'expectedPostDropoffPolyline',
      allowFieldValue: true,
    );
    builder.optionalTimestamp(data, 'startedAt');
    builder.optionalTimestamp(data, 'arrivedDestinationAt');
    builder.optionalTimestamp(data, 'postDropoffWindowStartedAt');
    builder.optionalTimestamp(data, 'postDropoffWindowEndedAt');
    builder.optionalTimestamp(data, 'baseArrivedAt');
    builder.optionalTimestamp(data, 'nextAssignmentAt');
    builder.optionalTimestamp(data, 'offDutyAt');
    builder.optionalTimestamp(data, 'noTripWindowStartedAt');
    builder.optionalTimestamp(data, 'noTripWindowEndedAt');
    builder.optionalTimestamp(data, 'retentionExpiresAt');
    builder.optionalTimestamp(data, 'updatedAt');
    return builder.build();
  }
}
