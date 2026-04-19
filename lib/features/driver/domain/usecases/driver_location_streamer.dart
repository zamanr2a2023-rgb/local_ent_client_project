import 'dart:async';
import 'dart:math' as math;

import '../../../../core/data/firebase/realtime_db_write_exception.dart';
import '../../../../core/logging/app_logger.dart';
import '../entities/driver_location.dart';
import '../entities/driver_tracking_failure.dart';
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
  final StreamController<DriverTrackingFailure> _failureController =
      StreamController<DriverTrackingFailure>.broadcast();

  StreamSubscription<DriverLocation>? _subscription;
  Timer? _timer;
  DriverLocation? _lastLocation;
  String? _driverId;
  DateTime? _lastFirestoreHeartbeatWriteAt;
  DateTime? _lastPresenceHeartbeatWriteAt;
  DateTime? _lastRtdbLocationWriteAt;
  DriverLocation? _lastRtdbLocationPayload;
  double? _lastSentHeading;
  double? _lastSentSpeed;
  Duration _presenceHeartbeatInterval = const Duration(seconds: 45);
  Duration _locationKeepAliveInterval = const Duration(seconds: 45);
  int _distanceDeltaThresholdMeters = 35;
  bool _hasReportedCriticalFailure = false;

  static const _firestoreHeartbeatWriteInterval = Duration(seconds: 120);
  static const _headingDeltaThreshold = 20;
  static const _speedDeltaThreshold = 1.5;
  static const _earthRadiusMeters = 6371000.0;
  static const _logger = AppLogger('DriverLocationStreamer');

  bool get isRunning => _subscription != null;
  Stream<DriverTrackingFailure> get failures => _failureController.stream;
  bool get _isDebugMode {
    var isDebugMode = false;
    assert(() {
      isDebugMode = true;
      return true;
    }(), 'Debug-only flag evaluation failed.');
    return isDebugMode;
  }

  Future<void> start({
    required String driverId,
    required int deviceDistanceThresholdMeters,
    required Duration presenceHeartbeatInterval,
    required Duration locationKeepAliveInterval,
    required int movementThresholdMeters,
    DriverLocation? initialLocation,
  }) async {
    if (isRunning) {
      _logger.info(
        'Stream de localização já está ativo.',
        driverId: driverId,
      );
      return;
    }
    _driverId = driverId;
    _presenceHeartbeatInterval = presenceHeartbeatInterval;
    _locationKeepAliveInterval = locationKeepAliveInterval;
    _distanceDeltaThresholdMeters = movementThresholdMeters;
    _hasReportedCriticalFailure = false;
    _logger.info(
      'A iniciar partilha de localização para $driverId.',
      driverId: driverId,
    );

    final resolvedInitialLocation =
        initialLocation ??
        await _deviceLocationRepository.fetchCurrentLocation();
    _lastLocation = resolvedInitialLocation;
    await _sendLocation(resolvedInitialLocation);

    _subscription = _deviceLocationRepository
        .watchLocationUpdates(
          distanceThresholdMeters: deviceDistanceThresholdMeters,
        )
        .listen(_handleLocationUpdate);

    _restartKeepAliveTimer();
  }

  void updatePublishingProfile({
    required Duration presenceHeartbeatInterval,
    required Duration locationKeepAliveInterval,
    required int movementThresholdMeters,
  }) {
    if (!isRunning) {
      _logger.warn(
        'Pedido para atualizar perfil de publicação sem stream ativo.',
        driverId: _driverId,
      );
      return;
    }
    final shouldRestartTimer =
        _locationKeepAliveInterval != locationKeepAliveInterval;
    _presenceHeartbeatInterval = presenceHeartbeatInterval;
    _locationKeepAliveInterval = locationKeepAliveInterval;
    _distanceDeltaThresholdMeters = movementThresholdMeters;
    _logger.info(
      'Perfil de publicação atualizado sem reiniciar stream.',
      driverId: _driverId,
    );
    if (shouldRestartTimer) {
      _restartKeepAliveTimer();
    }
  }

  Future<void> stop() async {
    _logger.info(
      'A parar partilha de localização.',
      driverId: _driverId,
    );
    await _subscription?.cancel();
    _subscription = null;
    _timer?.cancel();
    _timer = null;
    _lastLocation = null;
    _lastFirestoreHeartbeatWriteAt = null;
    _lastPresenceHeartbeatWriteAt = null;
    _lastRtdbLocationWriteAt = null;
    _lastRtdbLocationPayload = null;
    _lastSentHeading = null;
    _lastSentSpeed = null;
    _presenceHeartbeatInterval = const Duration(seconds: 45);
    _locationKeepAliveInterval = const Duration(seconds: 45);
    _distanceDeltaThresholdMeters = 35;
    _hasReportedCriticalFailure = false;
    _driverId = null;
  }

  Future<void> dispose() async {
    await stop();
    await _failureController.close();
  }

  void _handleLocationUpdate(DriverLocation location) {
    _lastLocation = location;
    _sendLocationSafely(location);
  }

  Future<void> _sendLocation(DriverLocation location) async {
    final driverId = _driverId;
    if (driverId == null) {
      _logger.warn(
        'Sem driverId para enviar localização.',
      );
      return;
    }
    final now = DateTime.now();
    final payload = DriverLocation(
      latitude: location.latitude,
      longitude: location.longitude,
      updatedAt: now,
      lastUpdatedAt: now,
      heading: _shouldSendHeading(location.heading) ? location.heading : null,
      speed: _shouldSendSpeed(location.speed) ? location.speed : null,
    );
    final shouldSendRtdbLocation = _shouldSendRtdbLocation(location, now);
    final shouldSendPresenceHeartbeat = _shouldSendPresenceHeartbeat(now);
    if (_isDebugMode) {
      _logger.debugSampled(
        shouldSendRtdbLocation
            ? 'RTDB location write HIT para $driverId.'
            : 'RTDB location write MISS para $driverId.',
        sampleKey: 'rtdb_location_write:$driverId',
        sampleRate: 0.2,
        driverId: driverId,
      );
      _logger.debugSampled(
        shouldSendPresenceHeartbeat
            ? 'RTDB presence heartbeat HIT para $driverId.'
            : 'RTDB presence heartbeat MISS para $driverId.',
        sampleKey: 'rtdb_presence_write:$driverId',
        sampleRate: 0.2,
        driverId: driverId,
      );
    }
    final shouldWriteHeartbeat = _shouldWriteFirestoreHeartbeat(now);
    if (_isDebugMode) {
      _logger.debugSampled(
        shouldWriteHeartbeat
            ? 'Heartbeat Firestore write HIT para $driverId.'
            : 'Heartbeat Firestore write MISS para $driverId.',
        sampleKey: 'firestore_heartbeat_write:$driverId',
        sampleRate: 0.2,
        driverId: driverId,
      );
    }
    if (shouldSendRtdbLocation) {
      _logger.debugSampled(
        'A enviar localização RTDB para $driverId.',
        sampleKey: 'rtdb_location_send:$driverId',
        sampleRate: 0.15,
        driverId: driverId,
      );
      await _locationRepository.updateLocation(driverId, payload);
      _lastRtdbLocationWriteAt = now;
      _lastRtdbLocationPayload = payload;
      if (payload.heading != null) {
        _lastSentHeading = payload.heading;
      }
      if (payload.speed != null) {
        _lastSentSpeed = payload.speed;
      }
    }
    if (shouldSendPresenceHeartbeat) {
      await _presenceStore.updateHeartbeat(driverId);
      _lastPresenceHeartbeatWriteAt = now;
    }
    if (shouldWriteHeartbeat) {
      await _heartbeatStore.updateLastSeenAt(driverId);
      _lastFirestoreHeartbeatWriteAt = now;
    }
  }

  bool _shouldWriteFirestoreHeartbeat(DateTime now) {
    final lastWriteAt = _lastFirestoreHeartbeatWriteAt;
    if (lastWriteAt == null) {
      return true;
    }
    return now.difference(lastWriteAt) >= _firestoreHeartbeatWriteInterval;
  }

  bool _shouldSendPresenceHeartbeat(DateTime now) {
    final lastWriteAt = _lastPresenceHeartbeatWriteAt;
    if (lastWriteAt == null) {
      return true;
    }
    return now.difference(lastWriteAt) >= _presenceHeartbeatInterval;
  }

  bool _shouldSendRtdbLocation(DriverLocation location, DateTime now) {
    final lastPayload = _lastRtdbLocationPayload;
    final lastWriteAt = _lastRtdbLocationWriteAt;
    if (lastPayload == null || lastWriteAt == null) {
      return true;
    }
    if (now.difference(lastWriteAt) >= _locationKeepAliveInterval) {
      return true;
    }
    if (_hasMeaningfulMovement(lastPayload, location)) {
      return true;
    }
    if (_hasMeaningfulHeadingChange(location.heading)) {
      return true;
    }
    if (_hasMeaningfulSpeedChange(location.speed)) {
      return true;
    }
    return false;
  }

  bool _hasMeaningfulMovement(DriverLocation previous, DriverLocation current) {
    final distanceMeters = _distanceMeters(
      previous.latitude,
      previous.longitude,
      current.latitude,
      current.longitude,
    );
    return distanceMeters >= _distanceDeltaThresholdMeters.toDouble();
  }

  bool _hasMeaningfulHeadingChange(double? heading) {
    final previous = _lastSentHeading;
    if (heading == null || previous == null) {
      return heading != previous;
    }
    final delta = (heading - previous).abs();
    final normalizedDelta = delta > 180 ? 360 - delta : delta;
    return normalizedDelta >= _headingDeltaThreshold;
  }

  bool _hasMeaningfulSpeedChange(double? speed) {
    final previous = _lastSentSpeed;
    if (speed == null || previous == null) {
      return speed != previous;
    }
    return (speed - previous).abs() >= _speedDeltaThreshold;
  }

  bool _shouldSendHeading(double? heading) {
    return _hasMeaningfulHeadingChange(heading);
  }

  bool _shouldSendSpeed(double? speed) {
    return _hasMeaningfulSpeedChange(speed);
  }

  double _distanceMeters(
    double startLatitude,
    double startLongitude,
    double endLatitude,
    double endLongitude,
  ) {
    final deltaLatitude = _toRadians(endLatitude - startLatitude);
    final deltaLongitude = _toRadians(endLongitude - startLongitude);
    final a =
        math.pow(math.sin(deltaLatitude / 2), 2) +
        math.cos(_toRadians(startLatitude)) *
            math.cos(_toRadians(endLatitude)) *
            math.pow(math.sin(deltaLongitude / 2), 2);
    final c = 2 * math.asin(math.sqrt(a));
    return _earthRadiusMeters * c;
  }

  double _toRadians(double degrees) {
    return degrees * (math.pi / 180);
  }

  void _restartKeepAliveTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(_locationKeepAliveInterval, (_) {
      final location = _lastLocation;
      if (location == null) {
        return;
      }
      _sendLocationSafely(location);
    });
  }

  void _sendLocationSafely(DriverLocation location) {
    _sendLocation(location).catchError((error) {
      if (error is RealtimeDbPermissionDeniedException) {
        final driverId = _driverId;
        _logger.error(
          'Falha crítica de autorização RTDB ao publicar localização do motorista. '
          'authUid=${error.currentAuthenticatedUid ?? 'none'} '
          'targetUserId=${error.targetUserId ?? 'unknown'} '
          'mismatch=${error.hasAuthMismatch}',
          driverId: driverId,
          error: error,
        );
        if (driverId != null) {
          _emitCriticalFailure(
            DriverTrackingFailure.realtimeDbPermissionDenied(
              driverId: driverId,
              path: error.path,
              action: error.action,
              currentAuthenticatedUid: error.currentAuthenticatedUid,
              targetUserId: error.targetUserId,
            ),
          );
          unawaited(_stopAfterCriticalFailure(driverId));
        }
        return;
      }
      _logger.error(
        'Erro ao enviar localização: $error',
        driverId: _driverId,
        error: error,
      );
    });
  }

  void _emitCriticalFailure(DriverTrackingFailure failure) {
    if (_hasReportedCriticalFailure) {
      return;
    }
    _hasReportedCriticalFailure = true;
    _failureController.add(failure);
  }

  Future<void> _stopAfterCriticalFailure(String driverId) async {
    try {
      await stop();
    } catch (error, stackTrace) {
      _logger.warn(
        'Falha ao parar stream após erro crítico RTDB.',
        driverId: driverId,
        error: error,
        stackTrace: stackTrace,
      );
    }
  }
}
