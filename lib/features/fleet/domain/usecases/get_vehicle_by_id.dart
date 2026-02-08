import 'dart:developer' as developer;

import '../entities/vehicle.dart';
import '../repositories/vehicle_repository.dart';

class GetVehicleById {
  GetVehicleById(this._repository);

  final VehicleRepository _repository;

  Future<Vehicle?> call(String vehicleId) {
    developer.log(
      'A obter viatura $vehicleId.',
      name: 'GetVehicleById',
    );
    return _repository.fetchVehicle(vehicleId);
  }
}
