import 'dart:developer';

import '../entities/vehicle.dart';
import '../repositories/fleet_repository.dart';

class FetchFleetVehiclesUseCase {
  FetchFleetVehiclesUseCase(this._repository);

  final FleetRepository _repository;

  Future<List<Vehicle>> execute() async {
    log('Fetching fleet vehicles.', name: 'FetchFleetVehiclesUseCase');
    return _repository.fetchVehicles();
  }
}
