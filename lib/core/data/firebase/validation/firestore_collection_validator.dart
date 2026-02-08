import 'firestore_validation_result.dart';
import 'firestore_write_action.dart';

abstract class FirestoreCollectionValidator {
  String get collectionKey;

  FirestoreValidationResult validateRead(
    String path,
    Map<String, dynamic> data,
  );

  FirestoreValidationResult validateWrite(
    String path,
    Map<String, dynamic> data,
    FirestoreWriteAction action,
  );
}
