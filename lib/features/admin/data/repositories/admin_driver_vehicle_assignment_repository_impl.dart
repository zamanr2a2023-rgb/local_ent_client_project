import 'dart:developer' as developer;

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/data/firebase/firestore_service.dart';
import '../../domain/entities/driver_vehicle_assignment.dart';
import '../../domain/repositories/admin_driver_vehicle_assignment_repository.dart';

class AdminDriverVehicleAssignmentRepositoryImpl
    implements AdminDriverVehicleAssignmentRepository {
  AdminDriverVehicleAssignmentRepositoryImpl(this._firestoreService);

  final FirestoreService _firestoreService;

  @override
  Stream<List<DriverVehicleAssignment>> watchAssignments() {
    developer.log(
      'A observar atribuições de viaturas.',
      name: 'AdminDriverVehicleAssignmentRepositoryImpl',
    );
    return _firestoreService.streamCollection(
      path: 'driverVehicleAssignments',
      queryBuilder: (collection) => collection,
      fromFirestore: _mapAssignment,
    );
  }

  @override
  Future<void> assignVehicleToDriver({
    required String driverId,
    required String vehicleId,
  }) async {
    developer.log(
      'A gravar atribuição da viatura $vehicleId para $driverId.',
      name: 'AdminDriverVehicleAssignmentRepositoryImpl',
    );
    final duplicates = await _firestoreService.getCollectionQuerySnapshot(
      path: 'driverVehicleAssignments',
      queryBuilder: (collection) =>
          collection.where('vehicleId', isEqualTo: vehicleId),
    );
    await _firestoreService.runBatch((batch) async {
      for (final doc in duplicates.docs) {
        if (doc.id == driverId) {
          continue;
        }
        batch.delete(doc.reference);
      }
      final assignmentRef = _firestoreService.document(
        'driverVehicleAssignments/$driverId',
      );
      batch.set(assignmentRef, {
        'vehicleId': vehicleId,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  DriverVehicleAssignment _mapAssignment(
    Map<String, dynamic> json,
    String id,
  ) {
    return DriverVehicleAssignment(
      driverId: id,
      vehicleId: json['vehicleId'] as String? ?? '',
      updatedAt: _mapTimestamp(json['updatedAt']),
    );
  }

  DateTime? _mapTimestamp(Object? value) {
    if (value is Timestamp) {
      return value.toDate();
    }
    if (value is DateTime) {
      return value;
    }
    if (value is String) {
      return DateTime.tryParse(value);
    }
    return null;
  }
}
