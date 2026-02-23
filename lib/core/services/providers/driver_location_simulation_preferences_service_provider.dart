import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../preferences/driver_location_simulation_preferences_service.dart';

final driverLocationSimulationPreferencesServiceProvider =
    Provider<DriverLocationSimulationPreferencesService>((ref) {
      final service = DriverLocationSimulationPreferencesService();
      ref.onDispose(service.dispose);
      return service;
    });
