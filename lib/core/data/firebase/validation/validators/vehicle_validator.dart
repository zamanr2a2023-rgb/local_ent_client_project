import '../firestore_collection_validator.dart';
import '../firestore_validation_builder.dart';
import '../firestore_validation_result.dart';
import '../firestore_write_action.dart';

class VehicleValidator implements FirestoreCollectionValidator {
  @override
  String get collectionKey => 'vehicles';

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
    builder.requireString(data, 'plate');
    builder.requireString(data, 'model');
    builder.requireInt(data, 'capacity');
    builder.requireBool(data, 'isActive');
    builder.requireString(data, 'notes');
    builder.requireTimestamp(data, 'createdAt');
    builder.requireTimestamp(data, 'updatedAt');
    _validateTransportType(builder, data);
    builder.optionalString(data, 'photoUrl');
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
      builder.requireString(data, 'plate');
      builder.requireString(data, 'model');
      builder.requireInt(data, 'capacity');
      builder.requireBool(data, 'isActive');
      builder.requireString(data, 'notes');
      builder.requireTimestamp(data, 'createdAt');
      builder.requireTimestamp(data, 'updatedAt');
    }
    builder.optionalString(data, 'plate');
    builder.optionalString(data, 'model');
    builder.optionalInt(data, 'capacity');
    builder.optionalBool(data, 'isActive');
    builder.optionalString(data, 'notes');
    _validateTransportType(builder, data);
    builder.optionalString(data, 'photoUrl');
    builder.optionalTimestamp(data, 'createdAt');
    builder.optionalTimestamp(data, 'updatedAt');
    return builder.build();
  }

  void _validateTransportType(
    FirestoreValidationBuilder builder,
    Map<String, dynamic> data,
  ) {
    final map = builder.optionalMap(data, 'defaultTransportType');
    if (map == null) {
      return;
    }
    builder.optionalString(map, 'id');
    builder.optionalString(map, 'name');
  }
}
