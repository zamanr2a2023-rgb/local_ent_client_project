import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../validation/firestore_schema_validator.dart';

final firestoreSchemaValidatorProvider = Provider<FirestoreSchemaValidator>((
  ref,
) {
  return FirestoreSchemaValidator();
});
