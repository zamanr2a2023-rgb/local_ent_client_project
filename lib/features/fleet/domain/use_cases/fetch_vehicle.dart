import 'dart:developer';

import '../entities/vehicle.dart';
import '../repositories/fleet_repository.dart';

class FetchVehicleUseCase {
  FetchVehicleUseCase(this._repository);

  final FleetRepository _repository;

  Future<Vehicle> execute(String vehicleId) async {
    log('Fetching vehicle for id=$vehicleId.', name: 'FetchVehicleUseCase');
    return _repository.fetchVehicle(vehicleId: vehicleId);
  }
}
