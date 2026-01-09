import 'dart:developer';

import '../../domain/entities/vehicle.dart';
import '../../domain/repositories/fleet_repository.dart';
import '../../../shared/data/mock_data_store.dart';

class MockFleetRepository implements FleetRepository {
  MockFleetRepository(this._store);

  final MockDataStore _store;

  @override
  Future<List<Vehicle>> fetchVehicles() async {
    log('Fetching fleet vehicles.', name: 'MockFleetRepository');
    return _store.fetchVehicles();
  }

  @override
  Future<Vehicle> fetchVehicle({required String vehicleId}) async {
    log('Fetching vehicle for id=$vehicleId.', name: 'MockFleetRepository');
    return _store.fetchVehicle(vehicleId);
  }
}
