import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../repositories/driver_repository.dart';
import '../repositories/driver_location_repository.dart';
import '../repositories/driver_status_store.dart';
import '../usecases/get_driver_status.dart';

final driverRepositoryProvider = Provider<DriverRepository>((ref) {
  throw UnimplementedError('DriverRepository deve ser fornecido.');
});

final driverLocationRepositoryProvider = Provider<DriverLocationRepository>((
  ref,
) {
  throw UnimplementedError('DriverLocationRepository deve ser fornecido.');
});

final driverStatusStoreProvider = Provider<DriverStatusStore>((ref) {
  throw UnimplementedError('DriverStatusStore deve ser fornecido.');
});

final getDriverStatusProvider = Provider<GetDriverStatus>((ref) {
  return GetDriverStatus(ref.watch(driverRepositoryProvider));
});
