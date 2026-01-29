import 'dart:developer' as developer;

import '../entities/driver_vehicle_assignment.dart';
import '../repositories/admin_driver_vehicle_assignment_repository.dart';

class WatchDriverVehicleAssignments {
  WatchDriverVehicleAssignments(this._repository);

  final AdminDriverVehicleAssignmentRepository _repository;

  Stream<List<DriverVehicleAssignment>> call() {
    developer.log(
      'A subscrever atribuições de viaturas.',
      name: 'WatchDriverVehicleAssignments',
    );
    return _repository.watchAssignments();
  }
}
