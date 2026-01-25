import 'dart:developer' as developer;

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/data/firebase/firestore_service.dart';
import '../../domain/repositories/driver_heartbeat_store.dart';

class DriverHeartbeatStoreImpl implements DriverHeartbeatStore {
  DriverHeartbeatStoreImpl(this._firestoreService);

  final FirestoreService _firestoreService;

  @override
  Future<void> updateLastSeenAt(String driverId) {
    final path = 'drivers/$driverId/status';
    developer.log(
      'A atualizar lastSeenAt do condutor em $path.',
      name: 'DriverHeartbeatStoreImpl',
    );
    return _firestoreService.updateDocument(
      path: path,
      data: {
        'lastSeenAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      },
    );
  }
}
