import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/repositories/driver_repository.dart';
import '../repositories/driver_repository_impl.dart';

final driverRepositoryImplementationProvider = Provider<DriverRepository>((
  ref,
) {
  return DriverRepositoryImpl();
});
