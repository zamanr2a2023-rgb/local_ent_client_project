import '../firestore_collection_validator.dart';
import '../firestore_validation_builder.dart';
import '../firestore_validation_result.dart';
import '../firestore_write_action.dart';

class TransportTypeValidator implements FirestoreCollectionValidator {
  @override
  String get collectionKey => 'transport_types';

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
    builder.requireString(data, 'name');
    builder.requireString(data, 'description');
    builder.optionalInt(data, 'packagePriceMultiplierBasisPoints');
    if (!data.containsKey('packagePriceMultiplierBasisPoints')) {
      builder.warn(
        'packagePriceMultiplierBasisPoints em falta; leitura usa 10000.',
      );
    }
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
      builder.requireString(data, 'name');
      builder.requireString(data, 'description');
      builder.requireInt(data, 'packagePriceMultiplierBasisPoints');
      builder.requireTimestamp(data, 'createdAt');
      builder.requireTimestamp(data, 'updatedAt');
    }
    builder.optionalString(data, 'name');
    builder.optionalString(data, 'description');
    builder.optionalInt(data, 'packagePriceMultiplierBasisPoints');
    builder.optionalTimestamp(data, 'createdAt');
    builder.optionalTimestamp(data, 'updatedAt');
    return builder.build();
  }
}
