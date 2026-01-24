import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../fleet/domain/entities/vehicle.dart';
import '../../../fleet/domain/providers/vehicle_domain_providers.dart';

final adminVehicleListProvider = StreamProvider<List<Vehicle>>((ref) {
  return ref.watch(watchVehiclesProvider)();
});
