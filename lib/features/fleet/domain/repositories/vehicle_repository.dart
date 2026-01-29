import 'dart:typed_data';

import '../entities/vehicle.dart';
import '../entities/vehicle_update.dart';

abstract class VehicleRepository {
  Future<Vehicle?> fetchVehicle(String vehicleId);

  Future<void> createVehicle(Vehicle vehicle);

  Future<void> updateVehicle(VehicleUpdate update);

  Future<void> deleteVehicle(String vehicleId);

  Stream<List<Vehicle>> watchVehicles();

  Future<String> uploadVehiclePhoto({
    required String vehicleId,
    required Uint8List bytes,
    required String contentType,
  });
}
