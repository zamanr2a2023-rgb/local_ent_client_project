import 'dart:async';
import 'dart:developer' as developer;

import '../entities/driver_location.dart';
import '../repositories/driver_device_location_repository.dart';
import '../repositories/driver_heartbeat_store.dart';
import '../repositories/driver_location_repository.dart';
import '../repositories/driver_presence_store.dart';

class DriverLocationStreamer {
  DriverLocationStreamer(
    this._deviceLocationRepository,
    this._locationRepository,
    this._heartbeatStore,
    this._presenceStore,
  );

  final DriverDeviceLocationRepository _deviceLocationRepository;
  final DriverLocationRepository _locationRepository;
  final DriverHeartbeatStore _heartbeatStore;
  final DriverPresenceStore _presenceStore;

  StreamSubscription<DriverLocation>? _subscription;
  Timer? _timer;
  DriverLocation? _lastLocation;
  String? _driverId;

  bool get isRunning => _subscription != null;

  Future<void> start({
    required String driverId,
    required Duration interval,
    required int distanceThresholdMeters,
  }) async {
    if (isRunning) {
      developer.log(
        'Stream de localização já está ativo.',
        name: 'DriverLocationStreamer',
      );
      return;
    }
    _driverId = driverId;
    developer.log(
      'A iniciar partilha de localização para $driverId.',
      name: 'DriverLocationStreamer',
    );

    final initialLocation = await _deviceLocationRepository
        .fetchCurrentLocation();
    _lastLocation = initialLocation;
    await _sendLocation(initialLocation);

    _subscription = _deviceLocationRepository
        .watchLocationUpdates(distanceThresholdMeters: distanceThresholdMeters)
        .listen(_handleLocationUpdate);

    _timer = Timer.periodic(interval, (_) {
      final location = _lastLocation;
      if (location == null) {
        return;
      }
      _sendLocationSafely(location);
    });
  }

  Future<void> stop() async {
    developer.log(
      'A parar partilha de localização.',
      name: 'DriverLocationStreamer',
    );
    await _subscription?.cancel();
    _subscription = null;
    _timer?.cancel();
    _timer = null;
    _lastLocation = null;
    _driverId = null;
  }

  void _handleLocationUpdate(DriverLocation location) {
    _lastLocation = location;
    _sendLocationSafely(location);
  }

  Future<void> _sendLocation(DriverLocation location) async {
    final driverId = _driverId;
    if (driverId == null) {
      developer.log(
        'Sem driverId para enviar localização.',
        name: 'DriverLocationStreamer',
      );
      return;
    }
    final now = DateTime.now();
    final payload = DriverLocation(
      latitude: location.latitude,
      longitude: location.longitude,
      updatedAt: now,
      lastUpdatedAt: now,
      heading: location.heading,
      speed: location.speed,
    );
    developer.log(
      'A enviar localização para $driverId.',
      name: 'DriverLocationStreamer',
    );
    await Future.wait([
      _locationRepository.updateLocation(driverId, payload),
      _heartbeatStore.updateLastSeenAt(driverId),
      _presenceStore.updateHeartbeat(driverId),
    ]);
  }

  void _sendLocationSafely(DriverLocation location) {
    _sendLocation(location).catchError((error) {
      developer.log(
        'Erro ao enviar localização: $error',
        name: 'DriverLocationStreamer',
      );
    });
  }
}
