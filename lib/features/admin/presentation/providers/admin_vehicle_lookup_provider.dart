import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../fleet/domain/entities/vehicle.dart';
import 'admin_vehicle_list_provider.dart';

final adminVehicleLookupProvider = Provider<Map<String, Vehicle>>((ref) {
  final vehiclesAsync = ref.watch(adminVehicleListProvider);
  return vehiclesAsync.maybeWhen(
    data: (vehicles) => <String, Vehicle>{
      for (final vehicle in vehicles) vehicle.id: vehicle,
    },
    orElse: () => <String, Vehicle>{},
  );
});
