import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

typedef FromFirestore<T> = T Function(Map<String, dynamic> json);
typedef ToFirestore<T> = Map<String, dynamic> Function(T value);

class FirestoreService {
  FirestoreService(this._firestore);

  final FirebaseFirestore _firestore;

  Future<T?> getDocument<T>({
    required String path,
    required FromFirestore<T> fromFirestore,
  }) async {
    debugPrint('FirestoreService: a obter documento em $path.');
    final snapshot = await _firestore.doc(path).get();
    if (!snapshot.exists) {
      debugPrint('FirestoreService: documento inexistente em $path.');
      return null;
    }

    final data = snapshot.data();
    if (data == null) {
      debugPrint('FirestoreService: dados vazios em $path.');
      return null;
    }

    return fromFirestore(data);
  }

  Future<void> setDocument<T>({
    required String path,
    required T value,
    required ToFirestore<T> toFirestore,
    SetOptions? options,
  }) async {
    debugPrint('FirestoreService: a gravar documento em $path.');
    await _firestore.doc(path).set(toFirestore(value), options);
  }
}
