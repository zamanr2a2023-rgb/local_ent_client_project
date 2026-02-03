import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import 'validation/firestore_path_parser.dart';
import 'validation/firestore_schema_validation_exception.dart';
import 'validation/firestore_schema_validator.dart';
import 'validation/firestore_validation_result.dart';
import 'validation/firestore_write_action.dart';

typedef FromFirestore<T> = T Function(Map<String, dynamic> json);
typedef ToFirestore<T> = Map<String, dynamic> Function(T value);
typedef FromFirestoreCollection<T> =
    T Function(Map<String, dynamic> json, String id);
typedef TransactionHandler<T> = Future<T> Function(Transaction transaction);

class FirestoreService {
  FirestoreService(this._firestore, [this._schemaValidator]);

  final FirebaseFirestore _firestore;
  final FirestoreSchemaValidator? _schemaValidator;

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

    final validation = _validateRead(path, data);
    if (validation != null && !validation.isValid) {
      _logCriticalValidation(path, validation.criticalIssues);
      return null;
    }
    if (validation != null && validation.hasWarnings) {
      _logWarningValidation(path, validation.warnings);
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
    final payload = toFirestore(value);
    _validateWrite(
      path: path,
      data: payload,
      action: options?.merge == true
          ? FirestoreWriteAction.merge
          : FirestoreWriteAction.create,
    );
    await _firestore.doc(path).set(payload, options);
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

    final results = <T>[];
    for (final doc in snapshot.docs) {
      final data = doc.data();
      if (data.isEmpty) {
        continue;
      }
      final validation = _validateRead('$path/${doc.id}', data);
      if (validation != null && !validation.isValid) {
        _logCriticalValidation('$path/${doc.id}', validation.criticalIssues);
        continue;
      }
      if (validation != null && validation.hasWarnings) {
        _logWarningValidation('$path/${doc.id}', validation.warnings);
      }
      results.add(fromFirestore(data, doc.id));
    }
    return results;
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
    final results = <T>[];
    for (final doc in snapshot.docs) {
      final data = doc.data();
      if (data.isEmpty) {
        continue;
      }
      final validation = _validateRead('$path/${doc.id}', data);
      if (validation != null && !validation.isValid) {
        _logCriticalValidation('$path/${doc.id}', validation.criticalIssues);
        continue;
      }
      if (validation != null && validation.hasWarnings) {
        _logWarningValidation('$path/${doc.id}', validation.warnings);
      }
      results.add(fromFirestore(data, doc.id));
    }
    return results;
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
    final snapshot = await queryBuilder(collection).get();
    for (final doc in snapshot.docs) {
      final data = doc.data();
      if (data.isEmpty) {
        continue;
      }
      final validation = _validateRead('$path/${doc.id}', data);
      if (validation != null && !validation.isValid) {
        _logCriticalValidation('$path/${doc.id}', validation.criticalIssues);
      } else if (validation != null && validation.hasWarnings) {
        _logWarningValidation('$path/${doc.id}', validation.warnings);
      }
    }
    return snapshot;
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
      final results = <T>[];
      for (final doc in snapshot.docs) {
        final data = doc.data();
        if (data.isEmpty) {
          continue;
        }
        final validation = _validateRead('$path/${doc.id}', data);
        if (validation != null && !validation.isValid) {
          _logCriticalValidation('$path/${doc.id}', validation.criticalIssues);
          continue;
        }
        if (validation != null && validation.hasWarnings) {
          _logWarningValidation('$path/${doc.id}', validation.warnings);
        }
        results.add(fromFirestore(data, doc.id));
      }
      return results;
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
      final validation = _validateRead(path, data);
      if (validation != null && !validation.isValid) {
        _logCriticalValidation(path, validation.criticalIssues);
        return null;
      }
      if (validation != null && validation.hasWarnings) {
        _logWarningValidation(path, validation.warnings);
      }
      return fromFirestore(data);
    });
  }

  Future<void> updateDocument({
    required String path,
    required Map<String, dynamic> data,
  }) async {
    debugPrint('FirestoreService: a atualizar documento em $path.');
    _validateWrite(
      path: path,
      data: data,
      action: FirestoreWriteAction.update,
    );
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

  void validateWrite({
    required String path,
    required Map<String, dynamic> data,
    required FirestoreWriteAction action,
  }) {
    _validateWrite(
      path: path,
      data: data,
      action: action,
    );
  }

  DocumentReference<Map<String, dynamic>> document(String path) {
    return _firestore.doc(path);
  }

  String generateDocumentId(String collectionPath) {
    debugPrint('FirestoreService: a gerar id em $collectionPath.');
    return _firestore.collection(collectionPath).doc().id;
  }

  FirestoreValidationResult? _validateRead(
    String path,
    Map<String, dynamic> data,
  ) {
    return _schemaValidator?.validateRead(path: path, data: data);
  }

  void _validateWrite({
    required String path,
    required Map<String, dynamic> data,
    required FirestoreWriteAction action,
  }) {
    if (_schemaValidator == null) {
      return;
    }
    final validation = _schemaValidator!.validateWrite(
      path: path,
      data: data,
      action: action,
    );
    if (!validation.isValid) {
      _logCriticalValidation(path, validation.criticalIssues);
      throw FirestoreSchemaValidationException(
        path: path,
        collectionKey: FirestorePathParser.collectionKeyFromPath(path),
        issues: validation.criticalIssues,
      );
    }
    if (validation.hasWarnings) {
      _logWarningValidation(path, validation.warnings);
    }
  }

  void _logCriticalValidation(String path, List<String> issues) {
    debugPrint(
      'FirestoreService: CRITICAL validação falhou em $path: ${issues.join(' | ')}',
    );
  }

  void _logWarningValidation(String path, List<String> warnings) {
    debugPrint(
      'FirestoreService: validação com avisos em $path: ${warnings.join(' | ')}',
    );
  }
}
