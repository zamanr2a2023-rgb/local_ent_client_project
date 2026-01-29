import 'dart:developer' as developer;
import 'dart:typed_data';

import '../../../../core/data/firebase/firebase_storage_service.dart';
import '../../../../core/data/firebase/firestore_service.dart';
import '../../../../core/data/media/image_compression_service.dart';
import '../../../../core/data/media/media_file_extension.dart';
import '../../domain/entities/vehicle.dart';
import '../../domain/entities/vehicle_update.dart';
import '../../domain/repositories/vehicle_repository.dart';
import '../mappers/vehicle_firestore_mapper.dart';

class VehicleRepositoryImpl implements VehicleRepository {
  VehicleRepositoryImpl(
    this._firestoreService,
    this._storageService,
    this._compressionService,
    this._mapper,
  );

  final FirestoreService _firestoreService;
  final FirebaseStorageService _storageService;
  final ImageCompressionService _compressionService;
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

  @override
  Future<void> updateVehicle(VehicleUpdate update) {
    final path = _vehiclePath(update.id);
    developer.log(
      'A atualizar viatura em $path.',
      name: 'VehicleRepositoryImpl',
    );
    return _firestoreService.updateDocument(
      path: path,
      data: _mapper.toUpdateJson(
        plate: update.plate,
        model: update.model,
        capacity: update.capacity,
        isActive: update.isActive,
        notes: update.notes,
        defaultTransportType: update.defaultTransportType,
        photoUrl: update.photoUrl,
      ),
    );
  }

  @override
  Future<void> deleteVehicle(String vehicleId) {
    final path = _vehiclePath(vehicleId);
    developer.log(
      'A apagar viatura em $path.',
      name: 'VehicleRepositoryImpl',
    );
    return _firestoreService.deleteDocument(path: path);
  }

  @override
  Stream<List<Vehicle>> watchVehicles() {
    return _firestoreService.streamCollection(
      path: 'vehicles',
      queryBuilder: (collection) => collection.orderBy('plate'),
      fromFirestore: (json, id) => _mapper.fromJson(json, id: id),
    );
  }

  @override
  Future<String> uploadVehiclePhoto({
    required String vehicleId,
    required Uint8List bytes,
    required String contentType,
  }) async {
    developer.log(
      'A enviar foto da viatura $vehicleId.',
      name: 'VehicleRepositoryImpl',
    );
    final compressed = await _compressionService.compress(
      bytes: bytes,
      contentType: contentType,
    );
    final extension = mediaFileExtension(compressed.contentType);
    final path = 'vehicles/$vehicleId/photo.$extension';
    return _storageService.uploadBytes(
      path: path,
      bytes: compressed.bytes,
      contentType: compressed.contentType,
    );
  }

  String _vehiclePath(String vehicleId) {
    return 'vehicles/$vehicleId';
  }
}
