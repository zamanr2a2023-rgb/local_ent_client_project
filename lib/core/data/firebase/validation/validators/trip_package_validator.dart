import '../firestore_collection_validator.dart';
import '../firestore_validation_builder.dart';
import '../firestore_validation_result.dart';
import '../firestore_write_action.dart';
import 'trip_package_validation_helpers.dart';

class TripPackageValidator implements FirestoreCollectionValidator {
  @override
  String get collectionKey => 'tripPackages';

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
    _validateCommonFields(builder, data, requireFields: true);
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
    _validateCommonFields(
      builder,
      data,
      requireFields: action == FirestoreWriteAction.create,
    );
    return builder.build();
  }

  void _validateCommonFields(
    FirestoreValidationBuilder builder,
    Map<String, dynamic> data, {
    required bool requireFields,
  }) {
    if (requireFields) {
      builder.requireNonEmptyString(data, 'name');
      builder.requireNonEmptyString(data, 'photoUrl');
      builder.requireNonEmptyString(data, 'description');
      builder.requireBool(data, 'isActive');
      builder.requireInt(data, 'snapshotVersion');
      builder.requireTimestamp(data, 'createdAt');
      builder.requireTimestamp(data, 'updatedAt');
    } else {
      builder.optionalNonEmptyString(data, 'name');
      builder.optionalNonEmptyString(data, 'photoUrl');
      builder.optionalNonEmptyString(data, 'description');
      builder.optionalBool(data, 'isActive');
      builder.optionalInt(data, 'snapshotVersion');
      builder.optionalTimestamp(data, 'createdAt');
      builder.optionalTimestamp(data, 'updatedAt');
    }

    builder.optionalTimestamp(data, 'archivedAt');
    validateTripPackageLocation(
      builder,
      data,
      'destination',
      requireFields: requireFields,
    );
    validateTripPackageMoney(
      builder,
      data,
      'price',
      requireFields: requireFields,
    );
    validateTripPackageTransportSnapshots(
      builder,
      data,
      'allowedTransportTypes',
      requireFields: requireFields,
      requireNonEmptyList: requireFields,
    );
  }
}
