import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../repositories/driver_repository.dart';
import '../usecases/get_driver_status.dart';

final driverRepositoryProvider = Provider<DriverRepository>((ref) {
  throw UnimplementedError('DriverRepository deve ser fornecido.');
});

final getDriverStatusProvider = Provider<GetDriverStatus>((ref) {
  return GetDriverStatus(ref.watch(driverRepositoryProvider));
});
