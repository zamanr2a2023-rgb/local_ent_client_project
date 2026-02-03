import '../firestore_collection_validator.dart';
import '../firestore_validation_builder.dart';
import '../firestore_validation_result.dart';
import '../firestore_write_action.dart';

class DriverVehicleAssignmentValidator implements FirestoreCollectionValidator {
  @override
  String get collectionKey => 'driverVehicleAssignments';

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
    builder.optionalString(data, 'vehicleId');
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
      builder.requireString(data, 'vehicleId');
      builder.requireTimestamp(data, 'updatedAt');
    }
    builder.optionalString(data, 'vehicleId');
    builder.optionalTimestamp(data, 'updatedAt');
    return builder.build();
  }
}
