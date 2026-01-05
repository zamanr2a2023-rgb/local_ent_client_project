import 'dart:developer';

import '../../../profiles/domain/entities/driver_profile.dart';
import '../../../shared/data/mock_data_store.dart';
import '../../domain/entities/driver_location.dart';
import 'driver_location_data_source.dart';

class LocalDriverLocationDataSource implements DriverLocationDataSource {
  LocalDriverLocationDataSource(this._store);

  final MockDataStore _store;

  @override
  Future<List<DriverLocation>> fetchAvailableDrivers() async {
    log('Loading available drivers from local source.', name: 'MapDataSource');
    final drivers = _store.fetchDriverProfiles();
    final availableDrivers = drivers
        .where((driver) => driver.availability == DriverAvailability.online)
        .map((driver) {
      final profile = _store.fetchUserProfile(driver.userId);
      final location = _store.fetchDriverLocation(driver.userId);
      return DriverLocation(
        id: driver.userId,
        name: profile.displayName,
        latitude: location.latitude,
        longitude: location.longitude,
        isOnline: true,
      );
    }).toList(growable: false);
    log(
      'Loaded ${availableDrivers.length} available drivers.',
      name: 'MapDataSource',
    );
    return availableDrivers;
  }
}
