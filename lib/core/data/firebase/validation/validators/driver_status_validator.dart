import '../firestore_collection_validator.dart';
import '../firestore_validation_builder.dart';
import '../firestore_validation_result.dart';
import '../firestore_write_action.dart';

class DriverStatusValidator implements FirestoreCollectionValidator {
  @override
  String get collectionKey => 'driverStatus';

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
    builder.requireBool(data, 'isAvailable');
    builder.requireBool(data, 'isActive');
    builder.requireBool(data, 'availabilityEnabled');
    builder.requireTimestamp(data, 'updatedAt');
    builder.optionalBool(data, 'isAvailable');
    builder.optionalBool(data, 'isActive');
    builder.optionalBool(data, 'availabilityEnabled');
    builder.optionalBool(data, 'isBusy');
    builder.optionalString(data, 'vehicleId');
    builder.optionalString(data, 'currentTripId');
    builder.optionalTimestamp(data, 'lastSeenAt');
    builder.optionalTimestamp(data, 'lastHeartbeatAlertAt');
    builder.optionalTimestamp(data, 'updatedAt');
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
      builder.requireBool(data, 'isAvailable');
      builder.requireBool(data, 'isActive');
      builder.requireBool(data, 'availabilityEnabled');
      builder.requireTimestamp(data, 'updatedAt');
    }
    builder.optionalBool(data, 'isAvailable');
    builder.optionalBool(data, 'isActive');
    builder.optionalBool(data, 'availabilityEnabled');
    builder.optionalBool(data, 'isBusy');
    builder.optionalString(data, 'vehicleId', allowFieldValue: true);
    builder.optionalString(data, 'currentTripId', allowFieldValue: true);
    builder.optionalTimestamp(data, 'lastSeenAt');
    builder.optionalTimestamp(data, 'lastHeartbeatAlertAt');
    builder.optionalTimestamp(data, 'updatedAt');
    return builder.build();
  }
}
