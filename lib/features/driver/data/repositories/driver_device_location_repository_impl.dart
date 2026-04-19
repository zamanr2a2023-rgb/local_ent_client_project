import 'dart:async';
import 'dart:developer' as developer;
import 'dart:io';

import 'package:geolocator/geolocator.dart';

import '../../domain/entities/driver_location.dart';
import '../../domain/repositories/driver_device_location_repository.dart';

class DriverDeviceLocationRepositoryImpl
    implements DriverDeviceLocationRepository {
  static const _initialLocationTimeout = Duration(seconds: 12);

  @override
  Future<DriverLocation> fetchCurrentLocation() async {
    developer.log(
      'A obter localização atual do dispositivo.',
      name: 'DriverDeviceLocationRepositoryImpl',
    );
    await _ensurePermissions();
    Position? position;
    try {
      position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.low,
        timeLimit: _initialLocationTimeout,
      );
    } on TimeoutException {
      developer.log(
        'Timeout ao obter localização atual. A tentar última posição conhecida.',
        name: 'DriverDeviceLocationRepositoryImpl',
      );
    }
    position ??= await Geolocator.getLastKnownPosition();
    if (position == null) {
      developer.log(
        'Sem posição atual nem última posição conhecida disponível.',
        name: 'DriverDeviceLocationRepositoryImpl',
      );
      throw Exception(
        'Não foi possível obter a localização inicial do dispositivo.',
      );
    }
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
      _ensurePermissions(),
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

  Future<void> _ensurePermissions() async {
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
  }
}
