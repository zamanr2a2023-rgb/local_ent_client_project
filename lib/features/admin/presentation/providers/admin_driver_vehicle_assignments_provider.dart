import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/driver_vehicle_assignment.dart';
import '../../application/providers/admin_driver_vehicle_assignment_domain_providers.dart';

final adminDriverVehicleAssignmentsProvider =
    StreamProvider<List<DriverVehicleAssignment>>((ref) {
      return ref.watch(watchDriverVehicleAssignmentsProvider)();
    });

final driverToVehicleAssignmentMapProvider = Provider<Map<String, String>>((
  ref,
) {
  final assignmentsAsync = ref.watch(adminDriverVehicleAssignmentsProvider);
  return assignmentsAsync.maybeWhen(
    data: (assignments) => {
      for (final assignment in assignments)
        if (assignment.vehicleId.isNotEmpty)
          assignment.driverId: assignment.vehicleId,
    },
    orElse: () => <String, String>{},
  );
});

final vehicleToDriverAssignmentMapProvider = Provider<Map<String, String>>((
  ref,
) {
  final assignmentsAsync = ref.watch(adminDriverVehicleAssignmentsProvider);
  return assignmentsAsync.maybeWhen(
    data: (assignments) => {
      for (final assignment in assignments)
        if (assignment.vehicleId.isNotEmpty)
          assignment.vehicleId: assignment.driverId,
    },
    orElse: () => <String, String>{},
  );
});
