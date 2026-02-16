import 'dart:developer' as developer;
import 'dart:io';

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
    await _ensurePermissions(requireBackground: true);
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
    final settings = _buildLocationSettings(
      distanceThresholdMeters: distanceThresholdMeters,
    );
    return Stream.fromFuture(
      _ensurePermissions(requireBackground: true),
    ).asyncExpand((_) {
      return Geolocator.getPositionStream(
        locationSettings: settings,
      ).map(_toDriverLocation);
    });
  }

  DriverLocation _toDriverLocation(Position position) {
    return DriverLocation(
      latitude: position.latitude,
      longitude: position.longitude,
      updatedAt: position.timestamp,
      lastUpdatedAt: DateTime.now(),
      heading: position.heading,
      speed: position.speed,
    );
  }

  LocationSettings _buildLocationSettings({
    required int distanceThresholdMeters,
  }) {
    const accuracy = LocationAccuracy.low;
    if (Platform.isAndroid) {
      return AndroidSettings(
        accuracy: accuracy,
        distanceFilter: distanceThresholdMeters,
        foregroundNotificationConfig: const ForegroundNotificationConfig(
          notificationTitle: 'Localização ativa',
          notificationText: 'A partilhar a tua localização durante as viagens.',
          enableWakeLock: true,
        ),
      );
    }
    if (Platform.isIOS) {
      return AppleSettings(
        accuracy: accuracy,
        distanceFilter: distanceThresholdMeters,
        allowBackgroundLocationUpdates: true,
        showBackgroundLocationIndicator: true,
      );
    }
    return LocationSettings(
      accuracy: accuracy,
      distanceFilter: distanceThresholdMeters,
    );
  }

  Future<void> _ensurePermissions({required bool requireBackground}) async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      developer.log(
        'Serviço de localização desativado.',
        name: 'DriverDeviceLocationRepositoryImpl',
      );
      throw Exception('Serviço de localização desativado.');
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      developer.log(
        'A solicitar permissão de localização.',
        name: 'DriverDeviceLocationRepositoryImpl',
      );
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      developer.log(
        'Permissão de localização negada.',
        name: 'DriverDeviceLocationRepositoryImpl',
      );
      throw Exception('Permissão de localização negada.');
    }

    if (requireBackground && permission != LocationPermission.always) {
      developer.log(
        'A solicitar permissão de localização em segundo plano.',
        name: 'DriverDeviceLocationRepositoryImpl',
      );
      final upgraded = await Geolocator.requestPermission();
      if (upgraded != LocationPermission.always) {
        developer.log(
          'Permissão de localização em segundo plano não concedida.',
          name: 'DriverDeviceLocationRepositoryImpl',
        );
      }
    }
  }
}
