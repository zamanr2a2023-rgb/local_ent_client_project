import 'dart:developer';

import '../../domain/entities/driver_location.dart';
import 'driver_location_data_source.dart';

class LocalDriverLocationDataSource implements DriverLocationDataSource {
  @override
  Future<List<DriverLocation>> fetchAvailableDrivers() async {
    log('Loading available drivers from local source.', name: 'MapDataSource');

    return const [
      DriverLocation(
        id: 'driver-001',
        name: 'Maya Lewis',
        latitude: 37.7793,
        longitude: -122.4192,
        isOnline: true,
      ),
      DriverLocation(
        id: 'driver-002',
        name: 'Chris Patel',
        latitude: 37.7689,
        longitude: -122.4312,
        isOnline: true,
      ),
      DriverLocation(
        id: 'driver-003',
        name: 'Sofia Alvarez',
        latitude: 37.7884,
        longitude: -122.4076,
        isOnline: true,
      ),
      DriverLocation(
        id: 'driver-004',
        name: 'Jordan Kim',
        latitude: 37.7652,
        longitude: -122.4031,
        isOnline: true,
      ),
    ];
  }
}
