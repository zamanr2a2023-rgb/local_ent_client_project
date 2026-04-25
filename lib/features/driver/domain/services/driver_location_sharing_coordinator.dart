import 'dart:async';

import '../../../../core/logging/app_logger.dart';
import '../entities/driver_status.dart';
import '../entities/driver_location.dart';
import '../entities/driver_tracking_failure.dart';
import '../entities/driver_tracking_permission_status.dart';
import '../../../trips/domain/entities/trip_state.dart';
import '../repositories/driver_presence_store.dart';
import '../usecases/driver_location_streamer.dart';
import '../usecases/is_background_tracking_trip_state.dart';
import '../usecases/save_driver_status_for_driver.dart';
import '../usecases/should_share_driver_location.dart';

class DriverLocationSharingCoordinator {
  DriverLocationSharingCoordinator({
    required DriverLocationStreamer streamer,
    required ShouldShareDriverLocation shouldShareDriverLocation,
    required DriverPresenceStore presenceStore,
    required IsBackgroundTrackingTripState isBackgroundTrackingTripState,
    required SaveDriverStatusForDriver saveDriverStatusForDriver,
  }) : _streamer = streamer,
       _shouldShareDriverLocation = shouldShareDriverLocation,
       _presenceStore = presenceStore,
       _isBackgroundTrackingTripState = isBackgroundTrackingTripState,
       _saveDriverStatusForDriver = saveDriverStatusForDriver {
    _streamerFailureSubscription = _streamer.failures.listen((failure) {
      _failureController.add(failure);
      unawaited(_handleTrackingFailure(failure));
    });
  }

  final DriverLocationStreamer _streamer;
  final ShouldShareDriverLocation _shouldShareDriverLocation;
  final DriverPresenceStore _presenceStore;
  final IsBackgroundTrackingTripState _isBackgroundTrackingTripState;
  final SaveDriverStatusForDriver _saveDriverStatusForDriver;
  final StreamController<DriverTrackingFailure> _failureController =
      StreamController<DriverTrackingFailure>.broadcast();
  late final StreamSubscription<DriverTrackingFailure>
  _streamerFailureSubscription;

  static const _idleDistanceThresholdMeters = 50;
  static const _idlePresenceHeartbeatInterval = Duration(seconds: 45);
  static const _idleLocationKeepAliveInterval = Duration(seconds: 45);
  static const _idleMovementThresholdMeters = 35;
  static const _operationalDistanceThresholdMeters = 15;
  static const _operationalForegroundPresenceHeartbeatInterval = Duration(
    seconds: 30,
  );
  static const _operationalForegroundLocationKeepAliveInterval = Duration(
    seconds: 30,
  );
  static const _operationalForegroundMovementThresholdMeters = 15;
  static const _operationalBackgroundPresenceHeartbeatInterval = Duration(
    seconds: 45,
  );
  static const _operationalBackgroundLocationKeepAliveInterval = Duration(
    seconds: 45,
  );
  static const _operationalBackgroundMovementThresholdMeters = 50;
  static const _logger = AppLogger('DriverLocationSharingCoordinator');

  String? _driverId;
  bool _isAvailable = false;
  TripState? _tripState;
  bool _isAppInForeground = true;
  bool _canTrackInBackground = false;
  int? _activeDeviceDistanceThresholdMeters;
  Duration? _activePresenceHeartbeatInterval;
  Duration? _activeLocationKeepAliveInterval;
  int? _activeMovementThresholdMeters;
  bool _isHandlingTrackingFailure = false;

  bool get isStreaming => _streamer.isRunning;
  Stream<DriverTrackingFailure> get failures => _failureController.stream;

  Future<void> setDriverContext({
    required String driverId,
    required bool isAvailable,
  }) async {
    _driverId = driverId;
    _isAvailable = isAvailable;
    await _presenceStore.startSession(
      driverId: driverId,
      isAvailable: _isAvailable,
    );
    await _refreshStreaming();
  }

  Future<void> updateAvailability(
    bool isAvailable, {
    DriverLocation? initialLocation,
  }) async {
    _isAvailable = isAvailable;
    final driverId = _driverId;
    if (driverId == null || driverId.isEmpty) {
      return;
    }
    if (!isAvailable) {
      await _presenceStore.syncAvailability(
        driverId: driverId,
        isAvailable: false,
      );
      await _refreshStreaming();
      return;
    }
    await _refreshStreaming(initialLocation: initialLocation);
    if (!_streamer.isRunning) {
      return;
    }
    await _presenceStore.syncAvailability(
      driverId: driverId,
      isAvailable: true,
    );
  }

  Future<void> updateTripState(TripState? tripState) async {
    _tripState = tripState;
    if (_driverId == null || _driverId!.isEmpty) {
      return;
    }
    await _refreshStreaming();
  }

  Future<void> updateAppVisibility({required bool isForeground}) async {
    _isAppInForeground = isForeground;
    if (_driverId == null || _driverId!.isEmpty) {
      return;
    }
    await _refreshStreaming();
  }

  Future<void> updateBackgroundCapability({
    required bool canTrackInBackground,
  }) async {
    _canTrackInBackground = canTrackInBackground;
    if (_driverId == null || _driverId!.isEmpty) {
      return;
    }
    await _refreshStreaming();
  }

  Future<void> stopAndReset() async {
    _logger.info(
      'A terminar partilha de localização e a limpar contexto.',
      driverId: _driverId,
    );
    final driverId = _driverId;
    if (driverId != null && driverId.isNotEmpty) {
      await _presenceStore.stopSession(driverId);
    }
    await _streamer.stop();
    _driverId = null;
    _isAvailable = false;
    _tripState = null;
    _isAppInForeground = true;
    _canTrackInBackground = false;
    _activeDeviceDistanceThresholdMeters = null;
    _activePresenceHeartbeatInterval = null;
    _activeLocationKeepAliveInterval = null;
    _activeMovementThresholdMeters = null;
  }

  Future<void> dispose() async {
    await _streamerFailureSubscription.cancel();
    await _failureController.close();
  }

  Future<void> _refreshStreaming({
    DriverLocation? initialLocation,
  }) async {
    final driverId = _driverId;
    if (driverId == null || driverId.isEmpty) {
      _logger.warn(
        'Sem driverId para coordenar partilha de localização.',
      );
      return;
    }
    final shouldShare = _shouldShareDriverLocation(
      isAvailable: _isAvailable,
      tripState: _tripState,
      isAppInForeground: _isAppInForeground,
      canTrackInBackground: _canTrackInBackground,
      permissionStatus: _canTrackInBackground
          ? DriverTrackingPermissionStatus.alwaysGranted
          : DriverTrackingPermissionStatus.foregroundOnly,
    );
    final profile = shouldShare ? _resolveStreamingProfile() : null;
    _logger.debug(
      'Partilha de localização definida para $shouldShare.',
      driverId: driverId,
    );
    if (shouldShare && !_streamer.isRunning) {
      if (!_isAppInForeground) {
        _logger.warn(
          'Tracking requerido em background sem stream armado. Arranque adiado para foreground.',
          driverId: driverId,
        );
        return;
      }
      if (profile == null) {
        _logger.warn(
          'Perfil de tracking ausente apesar de shouldShare=true.',
          driverId: driverId,
        );
        return;
      }
      final started = await _startStreaming(
        driverId: driverId,
        profile: profile,
        initialLocation: initialLocation,
      );
      if (started) {
        _rememberActiveProfile(profile);
      }
      return;
    }
    if (shouldShare && _streamer.isRunning) {
      if (profile == null) {
        _logger.warn(
          'Perfil de tracking ausente com stream ativo.',
          driverId: driverId,
        );
        return;
      }
      final deviceProfileChanged =
          _activeDeviceDistanceThresholdMeters !=
          profile.deviceDistanceThresholdMeters;
      final publishingProfileChanged =
          _activePresenceHeartbeatInterval !=
              profile.presenceHeartbeatInterval ||
          _activeLocationKeepAliveInterval !=
              profile.locationKeepAliveInterval ||
          _activeMovementThresholdMeters != profile.movementThresholdMeters;
      if (deviceProfileChanged) {
        _logger.info(
          'Perfil do dispositivo alterado. Reiniciar stream em foreground.',
          driverId: driverId,
        );
        if (!_isAppInForeground) {
          _logger.warn(
            'Reinício do stream evitado em background para respeitar restrições do SO.',
            driverId: driverId,
          );
          return;
        }
        await _streamer.stop();
        final started = await _startStreaming(
          driverId: driverId,
          profile: profile,
          initialLocation: initialLocation,
        );
        if (started) {
          _rememberActiveProfile(profile);
        }
        return;
      }
      if (publishingProfileChanged) {
        _streamer.updatePublishingProfile(
          presenceHeartbeatInterval: profile.presenceHeartbeatInterval,
          locationKeepAliveInterval: profile.locationKeepAliveInterval,
          movementThresholdMeters: profile.movementThresholdMeters,
        );
        _rememberActiveProfile(profile);
      }
      return;
    }
    if (!shouldShare && _streamer.isRunning) {
      await _streamer.stop();
      _activeDeviceDistanceThresholdMeters = null;
      _activePresenceHeartbeatInterval = null;
      _activeLocationKeepAliveInterval = null;
      _activeMovementThresholdMeters = null;
    }
  }

  Future<void> _handleTrackingFailure(DriverTrackingFailure failure) async {
    final driverId = _driverId;
    if (driverId == null || driverId != failure.driverId) {
      _logger.warn(
        'Falha de tracking ignorada por não corresponder ao contexto ativo.',
        driverId: driverId,
      );
      return;
    }
    if (_isHandlingTrackingFailure) {
      _logger.warn(
        'Falha crítica de tracking já está a ser processada.',
        driverId: driverId,
      );
      return;
    }
    _isHandlingTrackingFailure = true;
    _logger.error(
      'Tracking RTDB inválido. A desativar disponibilidade operacional.',
      driverId: driverId,
      error: StateError(
        'action=${failure.action} path=${failure.path} '
        'authUid=${failure.currentAuthenticatedUid ?? 'none'} '
        'targetUserId=${failure.targetUserId ?? 'unknown'} '
        'mismatch=${failure.hasAuthMismatch}',
      ),
    );
    try {
      _isAvailable = false;
      await _saveDriverStatusForDriver(
        driverId,
        const DriverStatus(isAvailable: false),
      );
    } catch (error, stackTrace) {
      _logger.error(
        'Falha ao persistir motorista indisponível após erro crítico de tracking.',
        driverId: driverId,
        error: error,
        stackTrace: stackTrace,
      );
    } finally {
      await _refreshStreaming();
      _isHandlingTrackingFailure = false;
    }
  }

  Future<bool> _startStreaming({
    required String driverId,
    required _DriverLocationSharingProfile profile,
    DriverLocation? initialLocation,
  }) async {
    try {
      await _streamer.start(
        driverId: driverId,
        deviceDistanceThresholdMeters: profile.deviceDistanceThresholdMeters,
        presenceHeartbeatInterval: profile.presenceHeartbeatInterval,
        locationKeepAliveInterval: profile.locationKeepAliveInterval,
        movementThresholdMeters: profile.movementThresholdMeters,
        initialLocation: initialLocation,
      );
      return true;
    } catch (error, stackTrace) {
      _logger.error(
        'Falha ao armar stream de tracking do motorista.',
        driverId: driverId,
        error: error,
        stackTrace: stackTrace,
      );
      try {
        await _streamer.stop();
      } catch (stopError, stopStackTrace) {
        _logger.warn(
          'Falha ao limpar stream após erro no arranque.',
          driverId: driverId,
          error: stopError,
          stackTrace: stopStackTrace,
        );
      }
      _activeDeviceDistanceThresholdMeters = null;
      _activePresenceHeartbeatInterval = null;
      _activeLocationKeepAliveInterval = null;
      _activeMovementThresholdMeters = null;
      return false;
    }
  }

  _DriverLocationSharingProfile _resolveStreamingProfile() {
    final isOperationalTrip = _isBackgroundTrackingTripState(_tripState);
    if (isOperationalTrip) {
      if (_isAppInForeground) {
        return const _DriverLocationSharingProfile(
          deviceDistanceThresholdMeters: _operationalDistanceThresholdMeters,
          presenceHeartbeatInterval:
              _operationalForegroundPresenceHeartbeatInterval,
          locationKeepAliveInterval:
              _operationalForegroundLocationKeepAliveInterval,
          movementThresholdMeters:
              _operationalForegroundMovementThresholdMeters,
        );
      }
      return const _DriverLocationSharingProfile(
        deviceDistanceThresholdMeters: _operationalDistanceThresholdMeters,
        presenceHeartbeatInterval:
            _operationalBackgroundPresenceHeartbeatInterval,
        locationKeepAliveInterval:
            _operationalBackgroundLocationKeepAliveInterval,
        movementThresholdMeters: _operationalBackgroundMovementThresholdMeters,
      );
    }
    return const _DriverLocationSharingProfile(
      deviceDistanceThresholdMeters: _idleDistanceThresholdMeters,
      presenceHeartbeatInterval: _idlePresenceHeartbeatInterval,
      locationKeepAliveInterval: _idleLocationKeepAliveInterval,
      movementThresholdMeters: _idleMovementThresholdMeters,
    );
  }

  void _rememberActiveProfile(_DriverLocationSharingProfile profile) {
    _activeDeviceDistanceThresholdMeters =
        profile.deviceDistanceThresholdMeters;
    _activePresenceHeartbeatInterval = profile.presenceHeartbeatInterval;
    _activeLocationKeepAliveInterval = profile.locationKeepAliveInterval;
    _activeMovementThresholdMeters = profile.movementThresholdMeters;
  }
}

class _DriverLocationSharingProfile {
  const _DriverLocationSharingProfile({
    required this.deviceDistanceThresholdMeters,
    required this.presenceHeartbeatInterval,
    required this.locationKeepAliveInterval,
    required this.movementThresholdMeters,
  });

  final int deviceDistanceThresholdMeters;
  final Duration presenceHeartbeatInterval;
  final Duration locationKeepAliveInterval;
  final int movementThresholdMeters;
}
