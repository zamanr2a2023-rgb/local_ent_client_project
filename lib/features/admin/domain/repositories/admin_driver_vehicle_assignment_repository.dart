import '../entities/driver_vehicle_assignment.dart';

abstract class AdminDriverVehicleAssignmentRepository {
  Stream<List<DriverVehicleAssignment>> watchAssignments();

  Future<void> assignVehicleToDriver({
    required String driverId,
    required String vehicleId,
  });
}
