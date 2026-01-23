import 'dart:developer' as developer;

import '../../../../core/data/firebase/firestore_service.dart';
import '../../domain/entities/vehicle.dart';
import '../../domain/repositories/vehicle_repository.dart';
import '../mappers/vehicle_firestore_mapper.dart';

class VehicleRepositoryImpl implements VehicleRepository {
  VehicleRepositoryImpl(this._firestoreService, this._mapper);

  final FirestoreService _firestoreService;
  final VehicleFirestoreMapper _mapper;

  @override
  Future<Vehicle?> fetchVehicle(String vehicleId) {
    final path = _vehiclePath(vehicleId);
    developer.log(
      'A obter viatura em $path.',
      name: 'VehicleRepositoryImpl',
    );
    return _firestoreService.getDocument(
      path: path,
      fromFirestore: (json) => _mapper.fromJson(json, id: vehicleId),
    );
  }

  @override
  Future<void> createVehicle(Vehicle vehicle) {
    final path = _vehiclePath(vehicle.id);
    developer.log(
      'A criar viatura em $path.',
      name: 'VehicleRepositoryImpl',
    );
    return _firestoreService.setDocument(
      path: path,
      value: vehicle,
      toFirestore: _mapper.toCreateJson,
    );
  }

  String _vehiclePath(String vehicleId) {
    return 'vehicles/$vehicleId';
  }
}
