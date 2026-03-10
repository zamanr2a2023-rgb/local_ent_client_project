import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/services/driver_tracking_permission_service.dart';
import '../services/geolocator_driver_tracking_permission_service.dart';

final driverTrackingPermissionServiceImplementationProvider =
    Provider<DriverTrackingPermissionService>((ref) {
      return GeolocatorDriverTrackingPermissionService();
    });
