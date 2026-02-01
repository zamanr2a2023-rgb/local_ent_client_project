import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

typedef FromFirestore<T> = T Function(Map<String, dynamic> json);
typedef ToFirestore<T> = Map<String, dynamic> Function(T value);
typedef FromFirestoreCollection<T> =
    T Function(Map<String, dynamic> json, String id);
typedef TransactionHandler<T> = Future<T> Function(Transaction transaction);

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

  Future<List<T>> getCollection<T>({
    required String path,
    required FromFirestoreCollection<T> fromFirestore,
  }) async {
    debugPrint('FirestoreService: a obter coleção em $path.');
    final snapshot = await _firestore.collection(path).get();
    if (snapshot.docs.isEmpty) {
      debugPrint('FirestoreService: coleção vazia em $path.');
      return <T>[];
    }

    return snapshot.docs
        .where((doc) => doc.data().isNotEmpty)
        .map((doc) => fromFirestore(doc.data(), doc.id))
        .toList();
  }

  Future<List<T>> getCollectionQuery<T>({
    required String path,
    required Query<Map<String, dynamic>> Function(
      CollectionReference<Map<String, dynamic>> collection,
    )
        queryBuilder,
    required FromFirestoreCollection<T> fromFirestore,
  }) async {
    debugPrint('FirestoreService: a obter coleção filtrada em $path.');
    final collection = _firestore.collection(path);
    final snapshot = await queryBuilder(collection).get();
    if (snapshot.docs.isEmpty) {
      debugPrint('FirestoreService: coleção filtrada vazia em $path.');
      return <T>[];
    }
    return snapshot.docs
        .where((doc) => doc.data().isNotEmpty)
        .map((doc) => fromFirestore(doc.data(), doc.id))
        .toList();
  }

  Future<QuerySnapshot<Map<String, dynamic>>> getCollectionQuerySnapshot({
    required String path,
    required Query<Map<String, dynamic>> Function(
      CollectionReference<Map<String, dynamic>> collection,
    )
        queryBuilder,
  }) async {
    debugPrint('FirestoreService: a obter snapshot de coleção em $path.');
    final collection = _firestore.collection(path);
    return queryBuilder(collection).get();
  }

  Stream<List<T>> streamCollection<T>({
    required String path,
    required Query<Map<String, dynamic>> Function(
      CollectionReference<Map<String, dynamic>> collection,
    )
        queryBuilder,
    required FromFirestoreCollection<T> fromFirestore,
  }) {
    debugPrint('FirestoreService: a subscrever coleção em $path.');
    final collection = _firestore.collection(path);
    return queryBuilder(collection).snapshots().map((snapshot) {
      if (snapshot.docs.isEmpty) {
        debugPrint('FirestoreService: coleção vazia em $path.');
        return <T>[];
      }
      return snapshot.docs
          .where((doc) => doc.data().isNotEmpty)
          .map((doc) => fromFirestore(doc.data(), doc.id))
          .toList();
    });
  }

  Stream<T?> streamDocument<T>({
    required String path,
    required FromFirestore<T> fromFirestore,
  }) {
    debugPrint('FirestoreService: a subscrever documento em $path.');
    return _firestore.doc(path).snapshots().map((snapshot) {
      if (!snapshot.exists) {
        debugPrint('FirestoreService: documento inexistente em $path.');
        return null;
      }
      final data = snapshot.data();
      if (data == null || data.isEmpty) {
        debugPrint('FirestoreService: documento vazio em $path.');
        return null;
      }
      return fromFirestore(data);
    });
  }

  Future<void> updateDocument({
    required String path,
    required Map<String, dynamic> data,
  }) async {
    debugPrint('FirestoreService: a atualizar documento em $path.');
    await _firestore.doc(path).update(data);
  }

  Future<void> deleteDocument({
    required String path,
  }) async {
    debugPrint('FirestoreService: a apagar documento em $path.');
    await _firestore.doc(path).delete();
  }

  Future<void> runBatch(
    Future<void> Function(WriteBatch batch) action,
  ) async {
    final batch = _firestore.batch();
    await action(batch);
    debugPrint('FirestoreService: a confirmar batch.');
    await batch.commit();
  }

  Future<T> runTransaction<T>(TransactionHandler<T> action) {
    return _firestore.runTransaction(action);
  }

  DocumentReference<Map<String, dynamic>> document(String path) {
    return _firestore.doc(path);
  }

  String generateDocumentId(String collectionPath) {
    debugPrint('FirestoreService: a gerar id em $collectionPath.');
    return _firestore.collection(collectionPath).doc().id;
  }
}
