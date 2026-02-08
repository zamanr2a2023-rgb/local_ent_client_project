import '../firestore_collection_validator.dart';
import '../firestore_validation_builder.dart';
import '../firestore_validation_result.dart';
import '../firestore_write_action.dart';

class CancellationPolicyValidator implements FirestoreCollectionValidator {
  @override
  String get collectionKey => 'config';

  @override
  FirestoreValidationResult validateRead(
    String path,
    Map<String, dynamic> data,
  ) {
    if (!path.endsWith('config/cancellation_policy')) {
      return FirestoreValidationResult.valid();
    }
    final builder = FirestoreValidationBuilder(
      path: path,
      collectionKey: collectionKey,
      mode: FirestoreValidationMode.read,
    );
    builder.optionalInt(data, 'preArrivalFeeCents');
    builder.optionalInt(data, 'postArrivalFeeCents');
    builder.optionalInt(data, 'noShowFeeCents');
    builder.optionalInt(data, 'noShowMinutes');
    return builder.build();
  }

  @override
  FirestoreValidationResult validateWrite(
    String path,
    Map<String, dynamic> data,
    FirestoreWriteAction action,
  ) {
    if (!path.endsWith('config/cancellation_policy')) {
      return FirestoreValidationResult.valid();
    }
    final builder = FirestoreValidationBuilder(
      path: path,
      collectionKey: collectionKey,
      mode: FirestoreValidationMode.write,
    );
    if (action == FirestoreWriteAction.create) {
      builder.requireInt(data, 'preArrivalFeeCents');
      builder.requireInt(data, 'postArrivalFeeCents');
      builder.requireInt(data, 'noShowFeeCents');
      builder.requireInt(data, 'noShowMinutes');
    }
    builder.optionalInt(data, 'preArrivalFeeCents');
    builder.optionalInt(data, 'postArrivalFeeCents');
    builder.optionalInt(data, 'noShowFeeCents');
    builder.optionalInt(data, 'noShowMinutes');
    return builder.build();
  }
}
