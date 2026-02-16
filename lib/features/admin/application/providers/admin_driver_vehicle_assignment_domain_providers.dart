import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/repositories/admin_driver_vehicle_assignment_repository.dart';
import '../../domain/usecases/assign_vehicle_to_driver.dart';
import '../../domain/usecases/watch_driver_vehicle_assignments.dart';

final adminDriverVehicleAssignmentRepositoryProvider =
    Provider<AdminDriverVehicleAssignmentRepository>((ref) {
      throw UnimplementedError(
        'AdminDriverVehicleAssignmentRepository deve ser fornecido.',
      );
    });

final watchDriverVehicleAssignmentsProvider =
    Provider<WatchDriverVehicleAssignments>((ref) {
      return WatchDriverVehicleAssignments(
        ref.watch(adminDriverVehicleAssignmentRepositoryProvider),
      );
    });

final assignVehicleToDriverProvider = Provider<AssignVehicleToDriver>((ref) {
  return AssignVehicleToDriver(
    ref.watch(adminDriverVehicleAssignmentRepositoryProvider),
  );
});
