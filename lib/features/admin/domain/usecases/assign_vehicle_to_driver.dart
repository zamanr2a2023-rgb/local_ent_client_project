import 'dart:developer' as developer;

import '../repositories/admin_driver_vehicle_assignment_repository.dart';

class AssignVehicleToDriver {
  AssignVehicleToDriver(this._repository);

  final AdminDriverVehicleAssignmentRepository _repository;

  Future<void> call({
    required String driverId,
    required String vehicleId,
  }) {
    developer.log(
      'A atribuir viatura $vehicleId ao motorista $driverId.',
      name: 'AssignVehicleToDriver',
    );
    return _repository.assignVehicleToDriver(
      driverId: driverId,
      vehicleId: vehicleId,
    );
  }
}
