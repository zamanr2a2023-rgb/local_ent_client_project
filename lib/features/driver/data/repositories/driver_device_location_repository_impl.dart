import 'dart:developer' as developer;

import 'package:geolocator/geolocator.dart';

import '../../domain/entities/driver_location.dart';
import '../../domain/repositories/driver_device_location_repository.dart';

class DriverDeviceLocationRepositoryImpl
    implements DriverDeviceLocationRepository {
  @override
  Future<DriverLocation> fetchCurrentLocation() async {
    developer.log(
      'A obter localização atual do dispositivo.',
      name: 'DriverDeviceLocationRepositoryImpl',
    );
    final position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.low,
    );
    return _toDriverLocation(position);
  }

  @override
  Stream<DriverLocation> watchLocationUpdates({
    required int distanceThresholdMeters,
  }) {
    developer.log(
      'A iniciar stream de localização com distância mínima de '
      '$distanceThresholdMeters metros.',
      name: 'DriverDeviceLocationRepositoryImpl',
    );
    final settings = LocationSettings(
      accuracy: LocationAccuracy.low,
      distanceFilter: distanceThresholdMeters,
    );
    return Geolocator.getPositionStream(
      locationSettings: settings,
    ).map(_toDriverLocation);
  }

  DriverLocation _toDriverLocation(Position position) {
    return DriverLocation(
      latitude: position.latitude,
      longitude: position.longitude,
      updatedAt: DateTime.now(),
      heading: position.heading,
      speed: position.speed,
    );
  }
}
