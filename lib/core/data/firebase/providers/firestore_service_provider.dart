import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../firestore_service.dart';
import 'firestore_schema_validator_provider.dart';

final firestoreServiceProvider = Provider<FirestoreService>((ref) {
  final validator = ref.read(firestoreSchemaValidatorProvider);
  return FirestoreService(
    FirebaseFirestore.instanceFor(app: Firebase.app()),
    validator,
  );
});
