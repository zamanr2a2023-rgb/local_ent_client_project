import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/repositories/driver_device_location_repository.dart';
import '../repositories/driver_device_location_repository_impl.dart';

final driverDeviceLocationRepositoryImplementationProvider =
    Provider<DriverDeviceLocationRepository>((ref) {
      return DriverDeviceLocationRepositoryImpl();
    });
