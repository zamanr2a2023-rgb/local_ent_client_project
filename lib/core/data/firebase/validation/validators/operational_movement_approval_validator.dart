import '../firestore_collection_validator.dart';
import '../firestore_validation_builder.dart';
import '../firestore_validation_result.dart';
import '../firestore_write_action.dart';
import 'operational_monitoring_validator_helpers.dart';

class OperationalMovementApprovalValidator
    implements FirestoreCollectionValidator {
  @override
  String get collectionKey => 'operationalMovementApprovals';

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
    builder.requireNonEmptyString(data, 'reason');
    builder.requireTimestamp(data, 'expiresAt');
    builder.requireNonEmptyString(data, 'approvedBy');
    builder.requireNonEmptyString(data, 'approvedByRole');
    builder.requireNonEmptyString(data, 'status');
    builder.optionalNonEmptyString(data, 'driverName');
    builder.optionalNonEmptyString(data, 'vehicleId');
    builder.optionalNonEmptyString(data, 'vehiclePlate');
    builder.optionalNonEmptyString(data, 'tripId');
    validateOperationalLocation(builder, data, 'destination');
    validateOperationalCircularGeofence(builder, data, 'allowedArea');
    builder.optionalNonEmptyString(data, 'incidentId');
    builder.requireTimestamp(data, 'createdAt');
    builder.requireTimestamp(data, 'updatedAt');
    builder.optionalTimestamp(data, 'retentionExpiresAt');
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
      builder.requireNonEmptyString(data, 'reason');
      builder.requireTimestamp(data, 'expiresAt');
      builder.requireNonEmptyString(data, 'approvedBy');
      builder.requireNonEmptyString(data, 'approvedByRole');
      builder.requireNonEmptyString(data, 'status');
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
    builder.optionalString(data, 'reason', allowFieldValue: true);
    builder.optionalTimestamp(data, 'expiresAt');
    validateOperationalLocation(builder, data, 'destination');
    validateOperationalCircularGeofence(builder, data, 'allowedArea');
    builder.optionalString(data, 'approvedBy', allowFieldValue: true);
    builder.optionalString(
      data,
      'approvedByRole',
      allowFieldValue: true,
    );
    builder.optionalString(data, 'status', allowFieldValue: true);
    builder.optionalString(data, 'incidentId', allowFieldValue: true);
    builder.optionalTimestamp(data, 'createdAt');
    builder.optionalTimestamp(data, 'updatedAt');
    builder.optionalTimestamp(data, 'retentionExpiresAt');
    return builder.build();
  }
}
