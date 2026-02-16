import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../fleet/domain/entities/vehicle.dart';
import '../../../fleet/application/providers/vehicle_domain_providers.dart';
import '../../../auth/presentation/providers/auth_status_provider.dart';

final adminVehicleListProvider = StreamProvider<List<Vehicle>>((ref) {
  final authStatus = ref.watch(authStatusProvider).asData?.value;
  if (authStatus == null || !authStatus.isAvailable) {
    return const Stream<List<Vehicle>>.empty();
  }
  return ref.watch(watchVehiclesProvider)();
});
