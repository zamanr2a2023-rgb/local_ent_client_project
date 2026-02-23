import 'dart:async';
import 'dart:math' as math;

import '../../../../core/logging/app_logger.dart';
import '../../../../core/services/preferences/driver_location_simulation_preferences_service.dart';
import '../../../trips/domain/entities/trip.dart';
import '../../domain/entities/driver_location.dart';
import '../../domain/repositories/driver_device_location_repository.dart';
import 'driver_location_simulation_motion.dart';
import 'driver_location_simulation_target.dart';

typedef CurrentDriverIdReader = String? Function();
typedef ActiveDriverTripWatcher = Stream<Trip?> Function(String driverId);
typedef LastDriverLocationReader = DriverLocation? Function();
typedef LastDriverLocationWriter = void Function(DriverLocation location);

class DevDriverDeviceLocationRepositoryDecorator
    implements DriverDeviceLocationRepository {
  DevDriverDeviceLocationRepositoryDecorator({
    required DriverDeviceLocationRepository delegate,
    required DriverLocationSimulationPreferencesService preferencesService,
    required CurrentDriverIdReader readCurrentDriverId,
    required ActiveDriverTripWatcher watchActiveTripForDriver,
  }) : _delegate = delegate,
       _preferencesService = preferencesService,
       _readCurrentDriverId = readCurrentDriverId,
       _watchActiveTripForDriver = watchActiveTripForDriver;

  final DriverDeviceLocationRepository _delegate;
  final DriverLocationSimulationPreferencesService _preferencesService;
  final CurrentDriverIdReader _readCurrentDriverId;
  final ActiveDriverTripWatcher _watchActiveTripForDriver;

  static const AppLogger _logger = AppLogger(
    'DevDriverDeviceLocationRepoDecorator',
  );
  static const Duration _tripSnapshotTimeout = Duration(seconds: 2);

  DriverLocation? _lastKnownRealLocation;

  @override
  Future<DriverLocation> fetchCurrentLocation() async {
    final snapshot = await _loadSimulationSnapshot();
    try {
      final location = await _delegate.fetchCurrentLocation();
      _cachedRealLocation = location;
      return location;
    } catch (error, stackTrace) {
      if (snapshot == null) {
        _logger.error(
          'Falha ao obter localização real sem contexto elegível de simulação.',
          error: error,
          stackTrace: stackTrace,
          driverId: _readCurrentDriverId(),
        );
        rethrow;
      }
      final fallback = const DriverLocationSimulationMotion().buildFallbackSeed(
        target: snapshot,
        now: DateTime.now(),
      );
      _logger.warn(
        'A usar seed simulado por falha de GPS no arranque.',
        tripId: snapshot.tripId,
        driverId: _readCurrentDriverId(),
        error: error,
        stackTrace: stackTrace,
      );
      return fallback;
    }
  }

  @override
  Stream<DriverLocation> watchLocationUpdates({
    required int distanceThresholdMeters,
  }) {
    final session = _DevDriverDeviceLocationStreamSession(
      delegate: _delegate,
      preferencesService: _preferencesService,
      readCurrentDriverId: _readCurrentDriverId,
      watchActiveTripForDriver: _watchActiveTripForDriver,
      readLastKnownRealLocation: () => _cachedRealLocation,
      writeLastKnownRealLocation: (location) => _cachedRealLocation = location,
      distanceThresholdMeters: distanceThresholdMeters,
    );
    return session.stream;
  }

  DriverLocation? get _cachedRealLocation => _lastKnownRealLocation;

  set _cachedRealLocation(DriverLocation location) {
    _lastKnownRealLocation = location;
  }

  Future<DriverLocationSimulationTarget?> _loadSimulationSnapshot() async {
    final enabled = await _preferencesService.read();
    if (!enabled) {
      return null;
    }
    final driverId = _readCurrentDriverId();
    if (driverId == null || driverId.isEmpty) {
      return null;
    }
    try {
      final trip = await _watchActiveTripForDriver(
        driverId,
      ).first.timeout(_tripSnapshotTimeout);
      return DriverLocationSimulationTarget.fromTrip(trip);
    } on TimeoutException {
      _logger.warn(
        'Timeout ao obter trip ativa para decidir seed de simulação.',
        driverId: driverId,
      );
      return null;
    } catch (error, stackTrace) {
      _logger.warn(
        'Falha ao obter trip ativa para decidir seed de simulação.',
        driverId: driverId,
        error: error,
        stackTrace: stackTrace,
      );
      return null;
    }
  }
}

enum _DriverLocationSourceMode { none, real, simulated }

class _DevDriverDeviceLocationStreamSession {
  _DevDriverDeviceLocationStreamSession({
    required DriverDeviceLocationRepository delegate,
    required DriverLocationSimulationPreferencesService preferencesService,
    required CurrentDriverIdReader readCurrentDriverId,
    required ActiveDriverTripWatcher watchActiveTripForDriver,
    required LastDriverLocationReader readLastKnownRealLocation,
    required LastDriverLocationWriter writeLastKnownRealLocation,
    required int distanceThresholdMeters,
  }) : _delegate = delegate,
       _preferencesService = preferencesService,
       _readCurrentDriverId = readCurrentDriverId,
       _watchActiveTripForDriver = watchActiveTripForDriver,
       _readLastKnownRealLocation = readLastKnownRealLocation,
       _writeLastKnownRealLocation = writeLastKnownRealLocation,
       _distanceThresholdMeters = distanceThresholdMeters {
    _controller = StreamController<DriverLocation>(
      onListen: _handleListen,
      onCancel: _disposeResources,
    );
  }

  final DriverDeviceLocationRepository _delegate;
  final DriverLocationSimulationPreferencesService _preferencesService;
  final CurrentDriverIdReader _readCurrentDriverId;
  final ActiveDriverTripWatcher _watchActiveTripForDriver;
  final LastDriverLocationReader _readLastKnownRealLocation;
  final LastDriverLocationWriter _writeLastKnownRealLocation;
  final int _distanceThresholdMeters;

  static const AppLogger _logger = AppLogger(
    'DevDriverDeviceLocationStreamSession',
  );
  static const DriverLocationSimulationMotion _motion =
      DriverLocationSimulationMotion();
  static const Duration _simulationTickInterval = Duration(seconds: 4);
  static const double _simulationSpeedMetersPerSecond = 8;
  static const double _arrivalThresholdMeters = 25;
  static const double _minSimulationEmitDistanceMeters = 25;

  late final StreamController<DriverLocation> _controller;
  StreamSubscription<bool>? _toggleSubscription;
  StreamSubscription<Trip?>? _tripSubscription;
  StreamSubscription<DriverLocation>? _activeSourceSubscription;
  Timer? _simulationTimer;

  bool _isDisposed = false;
  bool _simulationEnabled = false;
  String? _driverId;
  DriverLocationSimulationTarget? _simulationTarget;
  _DriverLocationSourceMode _activeSourceMode = _DriverLocationSourceMode.none;
  String? _activeSimulationTripId;
  DriverLocation? _lastSimulatedLocation;
  DriverLocation? _lastSimulatedEmittedLocation;
  DateTime? _lastSimulationTickAt;
  bool _isSimulationArrived = false;

  bool _isRefreshingSource = false;
  bool _refreshSourceQueued = false;
  int _activeSourceGeneration = 0;

  Stream<DriverLocation> get stream => _controller.stream;

  void _handleListen() {
    unawaited(_initialize());
  }

  Future<void> _initialize() async {
    _driverId = _readCurrentDriverId();
    final driverId = _driverId;
    if (driverId == null || driverId.isEmpty) {
      _logger.warn('Sem driverId. A iniciar fonte real sem watch de trip.');
    } else {
      _logger.info(
        'A iniciar sessão de stream de localização com watch de trip.',
        driverId: driverId,
      );
      _tripSubscription = _watchActiveTripForDriver(driverId).listen(
        _handleTripUpdate,
        onError: (Object error, StackTrace stackTrace) {
          _logger.warn(
            'Erro ao observar trip ativa para simulação.',
            driverId: driverId,
            error: error,
            stackTrace: stackTrace,
          );
          _simulationTarget = null;
          _queueSourceRefresh();
        },
      );
    }

    _toggleSubscription = _preferencesService.watch().listen(
      (enabled) {
        _simulationEnabled = enabled;
        _logger.info(
          'Toggle de simulação observado: $enabled.',
          driverId: _driverId,
        );
        _queueSourceRefresh();
      },
      onError: (Object error, StackTrace stackTrace) {
        _logger.warn(
          'Erro ao observar toggle de simulação. A manter fonte real.',
          driverId: _driverId,
          error: error,
          stackTrace: stackTrace,
        );
        _simulationEnabled = false;
        _queueSourceRefresh();
      },
    );

    _queueSourceRefresh();
  }

  void _handleTripUpdate(Trip? trip) {
    _simulationTarget = DriverLocationSimulationTarget.fromTrip(trip);
    _queueSourceRefresh();
  }

  void _queueSourceRefresh() {
    if (_isDisposed) {
      return;
    }
    if (_isRefreshingSource) {
      _refreshSourceQueued = true;
      return;
    }
    _isRefreshingSource = true;
    unawaited(_runSourceRefreshLoop());
  }

  Future<void> _runSourceRefreshLoop() async {
    do {
      _refreshSourceQueued = false;
      try {
        await _refreshSource();
      } catch (error, stackTrace) {
        _logger.error(
          'Falha ao trocar fonte de localização.',
          driverId: _driverId,
          tripId: _simulationTarget?.tripId,
          error: error,
          stackTrace: stackTrace,
        );
        await _fallbackToRealSource();
      }
    } while (_refreshSourceQueued && !_isDisposed);
    _isRefreshingSource = false;
  }

  Future<void> _refreshSource() async {
    if (_isDisposed) {
      return;
    }
    final desiredMode = _desiredMode;
    final desiredTripId = _simulationTarget?.tripId;
    final shouldRestartSimulatedSource =
        desiredMode == _DriverLocationSourceMode.simulated &&
        (_activeSourceMode != _DriverLocationSourceMode.simulated ||
            _activeSimulationTripId != desiredTripId);
    if (desiredMode == _activeSourceMode && !shouldRestartSimulatedSource) {
      return;
    }
    await _stopActiveSource();
    if (_isDisposed) {
      return;
    }
    switch (desiredMode) {
      case _DriverLocationSourceMode.real:
        await _startRealSource();
        return;
      case _DriverLocationSourceMode.simulated:
        await _startSimulatedSource();
        return;
      case _DriverLocationSourceMode.none:
        return;
    }
  }

  _DriverLocationSourceMode get _desiredMode {
    if (_simulationEnabled && _simulationTarget != null) {
      return _DriverLocationSourceMode.simulated;
    }
    return _DriverLocationSourceMode.real;
  }

  Future<void> _startRealSource() async {
    final generation = ++_activeSourceGeneration;
    _activeSourceMode = _DriverLocationSourceMode.real;
    _activeSimulationTripId = null;
    _logger.info(
      'Ativar fonte real de localização.',
      driverId: _driverId,
    );
    _activeSourceSubscription = _delegate
        .watchLocationUpdates(distanceThresholdMeters: _distanceThresholdMeters)
        .listen(
          (location) {
            if (_isDisposed ||
                generation != _activeSourceGeneration ||
                _activeSourceMode != _DriverLocationSourceMode.real) {
              return;
            }
            _writeLastKnownRealLocation(location);
            _safeAdd(location);
          },
          onError: (Object error, StackTrace stackTrace) {
            if (_isDisposed || generation != _activeSourceGeneration) {
              return;
            }
            _logger.error(
              'Erro na fonte real de localização.',
              driverId: _driverId,
              error: error,
              stackTrace: stackTrace,
            );
            _safeAddError(error, stackTrace);
          },
          onDone: () {
            if (_isDisposed || generation != _activeSourceGeneration) {
              return;
            }
            _logger.warn(
              'Fonte real de localização terminou.',
              driverId: _driverId,
            );
          },
        );
  }

  Future<void> _startSimulatedSource() async {
    final target = _simulationTarget;
    if (target == null) {
      await _startRealSource();
      return;
    }
    final generation = ++_activeSourceGeneration;
    _activeSourceMode = _DriverLocationSourceMode.simulated;
    _activeSimulationTripId = target.tripId;
    _isSimulationArrived = false;
    _lastSimulatedEmittedLocation = null;
    _lastSimulationTickAt = DateTime.now();
    _logger.info(
      'Ativar fonte simulada de localização.',
      driverId: _driverId,
      tripId: target.tripId,
    );
    try {
      final seed = await _buildSimulationSeed(target);
      if (_isDisposed ||
          generation != _activeSourceGeneration ||
          _activeSourceMode != _DriverLocationSourceMode.simulated) {
        return;
      }
      _lastSimulatedLocation = seed;
      _emitSimulatedLocationIfNeeded(
        seed,
        force: true,
        reason: 'seed',
      );
      _simulationTimer = Timer.periodic(_simulationTickInterval, (_) {
        unawaited(_handleSimulationTick(generation));
      });
    } catch (error, stackTrace) {
      _logger.error(
        'Falha ao iniciar fonte simulada. A recuar para fonte real.',
        driverId: _driverId,
        tripId: target.tripId,
        error: error,
        stackTrace: stackTrace,
      );
      await _fallbackToRealSource();
    }
  }

  Future<DriverLocation> _buildSimulationSeed(
    DriverLocationSimulationTarget target,
  ) async {
    final cachedRealLocation = _readLastKnownRealLocation();
    if (cachedRealLocation != null) {
      _logger.info(
        'Seed de simulação: última localização real em memória.',
        driverId: _driverId,
        tripId: target.tripId,
      );
      return DriverLocation(
        latitude: cachedRealLocation.latitude,
        longitude: cachedRealLocation.longitude,
        updatedAt: DateTime.now(),
        lastUpdatedAt: DateTime.now(),
        heading: cachedRealLocation.heading,
        speed: 0,
      );
    }
    try {
      final realLocation = await _delegate.fetchCurrentLocation();
      _writeLastKnownRealLocation(realLocation);
      _logger.info(
        'Seed de simulação: localização real obtida no arranque.',
        driverId: _driverId,
        tripId: target.tripId,
      );
      return DriverLocation(
        latitude: realLocation.latitude,
        longitude: realLocation.longitude,
        updatedAt: DateTime.now(),
        lastUpdatedAt: DateTime.now(),
        heading: realLocation.heading,
        speed: 0,
      );
    } catch (error, stackTrace) {
      final fallback = _motion.buildFallbackSeed(
        target: target,
        now: DateTime.now(),
      );
      _logger.warn(
        'Seed de simulação por fallback determinístico.',
        driverId: _driverId,
        tripId: target.tripId,
        error: error,
        stackTrace: stackTrace,
      );
      return fallback;
    }
  }

  Future<void> _handleSimulationTick(int generation) async {
    if (_isDisposed ||
        generation != _activeSourceGeneration ||
        _activeSourceMode != _DriverLocationSourceMode.simulated) {
      return;
    }
    final target = _simulationTarget;
    final previous = _lastSimulatedLocation;
    if (target == null || previous == null) {
      return;
    }
    try {
      final now = DateTime.now();
      final previousTickAt = _lastSimulationTickAt ?? now;
      final elapsed = now.difference(previousTickAt);
      _lastSimulationTickAt = now;
      final nextLocation = _motion.moveTowardsTarget(
        current: previous,
        target: target,
        now: now,
        elapsed: elapsed,
        speedMetersPerSecond: _simulationSpeedMetersPerSecond,
        arrivalThresholdMeters: _arrivalThresholdMeters,
      );
      _lastSimulatedLocation = nextLocation;
      final distanceToPickup = _motion.distanceMeters(
        startLatitude: nextLocation.latitude,
        startLongitude: nextLocation.longitude,
        endLatitude: target.pickupLatitude,
        endLongitude: target.pickupLongitude,
      );
      final reachedPickup = distanceToPickup <= _arrivalThresholdMeters;
      _emitSimulatedLocationIfNeeded(
        nextLocation,
        force: reachedPickup,
        reason: reachedPickup ? 'arrival' : 'tick',
      );
      if (reachedPickup && !_isSimulationArrived) {
        _isSimulationArrived = true;
        _logger.info(
          'Simulação de aproximação chegou à zona de recolha. A parar movimento.',
          driverId: _driverId,
          tripId: target.tripId,
        );
        _simulationTimer?.cancel();
        _simulationTimer = null;
      }
    } catch (error, stackTrace) {
      _logger.error(
        'Erro na fonte simulada de localização.',
        driverId: _driverId,
        tripId: _simulationTarget?.tripId,
        error: error,
        stackTrace: stackTrace,
      );
      await _fallbackToRealSource();
    }
  }

  void _emitSimulatedLocationIfNeeded(
    DriverLocation location, {
    required bool force,
    required String reason,
  }) {
    final previousEmitted = _lastSimulatedEmittedLocation;
    if (!force && previousEmitted != null) {
      final movedDistance = _motion.distanceMeters(
        startLatitude: previousEmitted.latitude,
        startLongitude: previousEmitted.longitude,
        endLatitude: location.latitude,
        endLongitude: location.longitude,
      );
      if (movedDistance < _effectiveSimulationEmitDistanceMeters) {
        return;
      }
    }
    _lastSimulatedEmittedLocation = location;
    _safeAdd(location);
    _logger.debugSampled(
      'Emissão de localização simulada ($reason).',
      sampleKey:
          'sim_emit:${_simulationTarget?.tripId ?? 'sem_trip'}:${_driverId ?? 'sem_driver'}',
      sampleRate: 0.35,
      driverId: _driverId,
      tripId: _simulationTarget?.tripId,
    );
  }

  double get _effectiveSimulationEmitDistanceMeters {
    return math.max(
      _distanceThresholdMeters.toDouble(),
      _minSimulationEmitDistanceMeters,
    );
  }

  Future<void> _fallbackToRealSource() async {
    if (_isDisposed) {
      return;
    }
    _logger.warn(
      'Fallback determinístico para fonte real de localização.',
      driverId: _driverId,
      tripId: _simulationTarget?.tripId,
    );
    await _stopActiveSource();
    if (_isDisposed) {
      return;
    }
    await _startRealSource();
  }

  Future<void> _stopActiveSource() async {
    _activeSourceGeneration++;
    _simulationTimer?.cancel();
    _simulationTimer = null;
    await _activeSourceSubscription?.cancel();
    _activeSourceSubscription = null;
    _activeSourceMode = _DriverLocationSourceMode.none;
    _activeSimulationTripId = null;
    _lastSimulatedLocation = null;
    _lastSimulatedEmittedLocation = null;
    _lastSimulationTickAt = null;
    _isSimulationArrived = false;
  }

  void _safeAdd(DriverLocation location) {
    if (_isDisposed || _controller.isClosed) {
      return;
    }
    _controller.add(location);
  }

  void _safeAddError(Object error, StackTrace stackTrace) {
    if (_isDisposed || _controller.isClosed) {
      return;
    }
    _controller.addError(error, stackTrace);
  }

  Future<void> _disposeResources() async {
    if (_isDisposed) {
      return;
    }
    _isDisposed = true;
    await _toggleSubscription?.cancel();
    _toggleSubscription = null;
    await _tripSubscription?.cancel();
    _tripSubscription = null;
    await _stopActiveSource();
  }
}
