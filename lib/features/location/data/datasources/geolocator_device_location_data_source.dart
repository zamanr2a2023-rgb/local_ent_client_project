import 'dart:developer';

import 'package:geolocator/geolocator.dart';

import '../../domain/entities/device_location.dart';
import 'device_location_data_source.dart';

class GeolocatorDeviceLocationDataSource implements DeviceLocationDataSource {
  @override
  Future<DeviceLocation> getCurrentLocation() async {
    log('Requesting current device location.', name: 'DeviceLocationDataSource');
    final isEnabled = await Geolocator.isLocationServiceEnabled();
    if (!isEnabled) {
      log('Location services are disabled.', name: 'DeviceLocationDataSource');
      throw StateError('Location services are disabled.');
    }

    final position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.bestForNavigation,
    );
    log(
      'Current device location resolved '
      'lat=${position.latitude} lng=${position.longitude}.',
      name: 'DeviceLocationDataSource',
    );
    return DeviceLocation(
      latitude: position.latitude,
      longitude: position.longitude,
      heading: position.heading,
      accuracy: position.accuracy,
      speed: position.speed,
      timestamp: position.timestamp,
    );
  }

  @override
  Stream<DeviceLocation> watchLocation() async* {
    final isEnabled = await Geolocator.isLocationServiceEnabled();
    if (!isEnabled) {
      log('Location services are disabled.', name: 'DeviceLocationDataSource');
      throw StateError('Location services are disabled.');
    }

    final positionStream = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.bestForNavigation,
        distanceFilter: 10,
      ),
    );

    yield* positionStream.map(
      (position) => DeviceLocation(
        latitude: position.latitude,
        longitude: position.longitude,
        heading: position.heading,
        accuracy: position.accuracy,
        speed: position.speed,
        timestamp: position.timestamp,
      ),
    );
  }
}
