import 'dart:typed_data';

import '../repositories/vehicle_repository.dart';

class UploadVehiclePhoto {
  final VehicleRepository repository;

  const UploadVehiclePhoto(this.repository);

  Future<String> call({
    required String vehicleId,
    required Uint8List bytes,
    required String contentType,
  }) {
    return repository.uploadVehiclePhoto(
      vehicleId: vehicleId,
      bytes: bytes,
      contentType: contentType,
    );
  }
}
