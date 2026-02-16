import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/data/firebase/firestore_service.dart';
import '../../../../core/data/paths/driver_status_document_path.dart';
import '../../../../core/logging/app_logger.dart';
import '../../domain/repositories/driver_heartbeat_store.dart';

class DriverHeartbeatStoreImpl implements DriverHeartbeatStore {
  DriverHeartbeatStoreImpl(this._firestoreService);

  final FirestoreService _firestoreService;
  static const _logger = AppLogger('DriverHeartbeatStoreImpl');

  @override
  Future<void> updateLastSeenAt(String driverId) {
    final path = driverStatusDocumentPath(driverId);
    _logger.debugSampled(
      'A atualizar lastSeenAt do condutor em $path.',
      sampleKey: 'firestore_last_seen:$driverId',
      sampleRate: 0.1,
      driverId: driverId,
    );
    return _firestoreService.updateDocument(
      path: path,
      data: {
        'lastSeenAt': FieldValue.serverTimestamp(),
      },
    );
  }
}
