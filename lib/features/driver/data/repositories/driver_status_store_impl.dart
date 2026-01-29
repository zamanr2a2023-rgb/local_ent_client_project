import 'dart:developer' as developer;

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/data/firebase/firestore_service.dart';
import '../../../../core/data/paths/driver_status_document_path.dart';
import '../../domain/entities/driver_status.dart';
import '../../domain/repositories/driver_status_store.dart';
import '../mappers/driver_status_firestore_mapper.dart';

class DriverStatusStoreImpl implements DriverStatusStore {
  DriverStatusStoreImpl(this._firestoreService, this._mapper);

  final FirestoreService _firestoreService;
  final DriverStatusFirestoreMapper _mapper;

  @override
  Future<DriverStatus?> fetchStatus(String driverId) {
    final path = driverStatusDocumentPath(driverId);
    developer.log(
      'A obter estado do condutor em $path.',
      name: 'DriverStatusStoreImpl',
    );
    return _firestoreService.getDocument(
      path: path,
      fromFirestore: _mapper.fromJson,
    );
  }

  @override
  Future<void> saveStatus(String driverId, DriverStatus status) async {
    final path = driverStatusDocumentPath(driverId);
    developer.log(
      'A gravar estado do condutor em $path.',
      name: 'DriverStatusStoreImpl',
    );
    await _firestoreService.setDocument(
      path: path,
      value: status,
      toFirestore: _mapper.toJson,
      options: SetOptions(merge: true),
    );
    final locationPath = 'driverLocations/$driverId';
    developer.log(
      'A sincronizar disponibilidade do condutor em $locationPath.',
      name: 'DriverStatusStoreImpl',
    );
    await _firestoreService.setDocument<Map<String, dynamic>>(
      path: locationPath,
      value: {
        'isAvailable': status.isAvailable,
        'availabilityUpdatedAt': FieldValue.serverTimestamp(),
      },
      toFirestore: (value) => value,
      options: SetOptions(merge: true),
    );
  }

}
