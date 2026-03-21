import 'dart:async';
import 'dart:developer' as developer;
import 'dart:math' as math;

import '../entities/trip.dart';
import '../entities/trip_extension_status.dart';
import '../entities/trip_metering_snapshot.dart';
import '../entities/trip_route_point.dart';
import '../entities/trip_state.dart';
import '../repositories/trip_repository.dart';
import 'trip_metering_snapshot_write_policy.dart';
import 'trip_extension_window_policy.dart';
import '../usecases/transition_trip_state.dart';
import '../../../pricing/domain/services/pricing_multiplier_math.dart';
import '../../../pricing/domain/usecases/calculate_distance_tier_charge.dart';

class TripMeteringTracker {
  TripMeteringTracker(this._tripRepository, this._transitionTripState);

  static const Duration _tickInterval = Duration(seconds: 15);
  final TripExtensionWindowPolicy _extensionWindowPolicy =
      TripExtensionWindowPolicy();

  final TripRepository _tripRepository;
  final TransitionTripState _transitionTripState;
  final TripMeteringSnapshotWritePolicy _snapshotWritePolicy =
      const TripMeteringSnapshotWritePolicy();
  final CalculateDistanceTierCharge _calculateDistanceTierCharge =
      const CalculateDistanceTierCharge();
  final PricingMultiplierMath _pricingMultiplierMath =
      const PricingMultiplierMath();

  Timer? _tickTimer;
  Timer? _extensionTimer;
  Trip? _trip;
  TripState? _lastState;
  TripRoutePoint? _lastLocation;
  DateTime? _waitStartedAt;
  DateTime? _tripStartedAt;
  int _initialWaitMinutes = 0;
  int _initialTripMinutes = 0;
  double _totalDistanceKm = 0;
  String? _activeMultiplierId;
  DateTime? _lastSnapshotAt;
  TripMeteringSnapshot? _lastPersistedSnapshot;
  DateTime? _lastPersistedSnapshotAt;
  bool _isPersisting = false;
  bool _isFinalizing = false;
  bool _meteringWriteBlockedByPermissions = false;

  void handleTripUpdate({required Trip? trip, required String? actorId}) {
    if (trip == null) {
      _resetTracking();
      return;
    }
    final isNewTrip = _trip?.id != trip.id;
    final stateChanged = _lastState != trip.state;
    _trip = trip;
    _lastState = trip.state;
    if (isNewTrip) {
      _loadSnapshot(trip);
      developer.log(
        'A iniciar tracking de medição para ${trip.id}.',
        name: 'TripMeteringTracker',
      );
    }
    final lastUpdatedAt = trip.meteringSnapshot?.lastUpdatedAt;
    developer.log(
      'Estado da viagem ${trip.id}: ${trip.state.name}. '
      'Metering atualizado em: ${lastUpdatedAt?.toIso8601String() ?? 'n/a'}.',
      name: 'TripMeteringTracker',
    );

    if (trip.state == TripState.driverArrived) {
      _cancelExtensionTimer();
      _startWaitingIfNeeded(trip);
      _ensureTicking();
      if (isNewTrip || stateChanged) {
        _persistSnapshotSafely();
      }
      return;
    }

    if (trip.state == TripState.inTrip) {
      _cancelExtensionTimer();
      _startTripIfNeeded(trip);
      _ensureTicking();
      if (isNewTrip || stateChanged) {
        _persistSnapshotSafely();
      }
      return;
    }

    if (trip.state == TripState.arrivedDestination) {
      _stopTicking();
      _cancelExtensionTimer();
      _tripStartedAt = null;
      if (isNewTrip || stateChanged) {
        _persistSnapshotSafely();
      }
      return;
    }

    if (trip.state == TripState.extensionWindow) {
      _handleExtensionWindow(trip, actorId);
      if (isNewTrip || stateChanged) {
        _persistSnapshotSafely();
      }
      return;
    }

    if (trip.state == TripState.completed ||
        trip.state == TripState.chargeApplied) {
      _persistFinalSnapshotIfNeeded(trip);
      _resetTracking();
    }
  }

  void handleLocationUpdate(TripRoutePoint location) {
    final trip = _trip;
    if (trip == null || trip.state != TripState.inTrip) {
      _lastLocation = location;
      if (trip != null) {
        developer.log(
          'Ignorar localização para ${trip.id} em estado ${trip.state.name}.',
          name: 'TripMeteringTracker',
        );
      }
      return;
    }
    final lastLocation = _lastLocation;
    _lastLocation = location;
    if (lastLocation == null) {
      return;
    }
    final deltaKm = _haversineKm(
      lastLocation.latitude,
      lastLocation.longitude,
      location.latitude,
      location.longitude,
    );
    if (deltaKm <= 0) {
      return;
    }
    _totalDistanceKm += deltaKm;
  }

  void dispose() {
    _resetTracking();
  }

  void _loadSnapshot(Trip trip) {
    final snapshot = trip.meteringSnapshot;
    _initialWaitMinutes = snapshot?.totalWaitMinutes ?? 0;
    _initialTripMinutes = snapshot?.totalMinutes ?? 0;
    _totalDistanceKm = snapshot?.totalDistanceKm ?? 0;
    _activeMultiplierId = snapshot?.activeMultiplierId;
    _lastSnapshotAt = snapshot?.lastUpdatedAt;
    _lastPersistedSnapshot = snapshot;
    _lastPersistedSnapshotAt = snapshot?.lastUpdatedAt;
    _waitStartedAt = null;
    _tripStartedAt = null;
    _lastLocation = null;
  }

  void _startWaitingIfNeeded(Trip trip) {
    if (_waitStartedAt != null) {
      return;
    }
    var baseline =
        _lastSnapshotAt ??
        (_initialWaitMinutes == 0 ? trip.timestamps.arrivedAt : null);
    final arrivedAt = trip.timestamps.arrivedAt;
    if (arrivedAt != null &&
        (baseline == null || arrivedAt.isAfter(baseline))) {
      baseline = arrivedAt;
    }
    _waitStartedAt = baseline ?? DateTime.now();
    _tripStartedAt = null;
    developer.log(
      'A iniciar contagem de espera.',
      name: 'TripMeteringTracker',
    );
    if (baseline != null) {
      developer.log(
        'Contagem de espera baseada em ${baseline.toIso8601String()}.',
        name: 'TripMeteringTracker',
      );
    }
  }

  void _startTripIfNeeded(Trip trip) {
    if (_tripStartedAt == null) {
      var baseline =
          _lastSnapshotAt ??
          (_initialTripMinutes == 0 ? trip.timestamps.startedAt : null);
      final startedAt = trip.timestamps.startedAt;
      if (startedAt != null &&
          (baseline == null || startedAt.isAfter(baseline))) {
        baseline = startedAt;
      }
      _tripStartedAt = baseline ?? DateTime.now();
      _waitStartedAt = null;
      developer.log(
        'A iniciar contagem de viagem.',
        name: 'TripMeteringTracker',
      );
      if (baseline != null) {
        developer.log(
          'Contagem de viagem baseada em ${baseline.toIso8601String()}.',
          name: 'TripMeteringTracker',
        );
      }
    }
    _activeMultiplierId ??=
        trip.pricingSnapshot.appliedMultiplierId ??
        (trip.pricingSnapshot.multipliers.containsKey(trip.transportType.id)
            ? trip.transportType.id
            : null);
  }

  void _ensureTicking() {
    if (_tickTimer != null) {
      return;
    }
    _tickTimer = Timer.periodic(_tickInterval, (_) {
      _persistSnapshotSafely();
    });
  }

  void _stopTicking() {
    _tickTimer?.cancel();
    _tickTimer = null;
  }

  void _scheduleExtensionCompletion(
    Trip trip,
    String? actorId,
  ) {
    if (_extensionTimer != null) {
      return;
    }
    final remaining = _extensionWindowPolicy.remaining(
      trip.timestamps.extensionWindowAt,
      DateTime.now(),
    );
    developer.log(
      'A iniciar temporizador da janela de extensão para ${trip.id}.',
      name: 'TripMeteringTracker',
    );
    if (remaining == Duration.zero) {
      _completeExtensionWindow(trip, actorId);
      return;
    }
    _extensionTimer = Timer(remaining, () async {
      final currentTrip = _trip;
      if (currentTrip == null ||
          currentTrip.state != TripState.extensionWindow ||
          actorId == null) {
        return;
      }
      _completeExtensionWindow(currentTrip, actorId);
    });
  }

  void _completeExtensionWindow(Trip trip, String? actorId) {
    if (actorId == null) {
      return;
    }
    developer.log(
      'Janela de extensão terminada para ${trip.id}.',
      name: 'TripMeteringTracker',
    );
    _transitionTripState(
      tripId: trip.id,
      toState: TripState.completed,
      actorId: actorId,
    ).catchError((error) {
      developer.log(
        'Erro ao concluir viagem após extensão: $error',
        name: 'TripMeteringTracker',
      );
    });
  }

  void _handleExtensionWindow(Trip trip, String? actorId) {
    if (trip.extensionRequest.status == TripExtensionStatus.accepted) {
      _cancelExtensionTimer();
      _startExtensionWaiting(trip.extensionRequest.respondedAt);
      _ensureTicking();
      return;
    }
    _stopTicking();
    _scheduleExtensionCompletion(trip, actorId);
  }

  void _startExtensionWaiting(DateTime? respondedAt) {
    if (_waitStartedAt != null) {
      return;
    }
    _waitStartedAt = respondedAt ?? DateTime.now();
    _tripStartedAt = null;
    developer.log(
      'A iniciar contagem de espera após extensão.',
      name: 'TripMeteringTracker',
    );
  }

  void _persistSnapshotSafely() {
    if (_isPersisting || _meteringWriteBlockedByPermissions) {
      return;
    }
    unawaited(_persistSnapshot());
  }

  Future<void> _persistSnapshot() async {
    final trip = _trip;
    if (trip == null) {
      return;
    }
    _isPersisting = true;
    final now = DateTime.now();
    final totalWaitMinutes = _computeWaitMinutes(now);
    final totalTripMinutes = _computeTripMinutes(now);
    final estimatedCostMinor = _estimateCost(
      trip,
      totalWaitMinutes: totalWaitMinutes,
      totalTripMinutes: totalTripMinutes,
      totalDistanceKm: _totalDistanceKm,
    );
    final snapshot = TripMeteringSnapshot(
      totalMinutes: totalTripMinutes,
      totalWaitMinutes: totalWaitMinutes,
      totalDistanceKm: _totalDistanceKm,
      estimatedCostMinor: estimatedCostMinor,
      activeMultiplierId: _activeMultiplierId,
      lastUpdatedAt: now,
    );
    final shouldPersist = _snapshotWritePolicy.shouldPersist(
      snapshot: snapshot,
      now: now,
      lastPersistedSnapshot: _lastPersistedSnapshot,
      lastPersistedAt: _lastPersistedSnapshotAt,
      forcePersist: false,
    );
    if (!shouldPersist) {
      developer.log(
        'Metering skip para ${trip.id}: write minimization ativa.',
        name: 'TripMeteringTracker',
      );
      _isPersisting = false;
      return;
    }
    developer.log(
      'Persistir metering ${trip.id}: '
      'min=${snapshot.totalMinutes}, espera=${snapshot.totalWaitMinutes}, '
      'km=${snapshot.totalDistanceKm.toStringAsFixed(3)}.',
      name: 'TripMeteringTracker',
    );
    try {
      await _tripRepository.updateTripMeteringSnapshot(
        tripId: trip.id,
        snapshot: snapshot,
      );
      _lastSnapshotAt = now;
      _lastPersistedSnapshot = snapshot;
      _lastPersistedSnapshotAt = now;
    } catch (error) {
      developer.log(
        'Erro ao atualizar medição da viagem ${trip.id}: $error',
        name: 'TripMeteringTracker',
      );
      _handleMeteringWriteFailure(error, trip.id);
    } finally {
      _isPersisting = false;
    }
  }

  void _persistFinalSnapshotIfNeeded(Trip trip) {
    if (_isFinalizing || _meteringWriteBlockedByPermissions) {
      return;
    }
    final existing = trip.meteringSnapshot;
    final now = DateTime.now();
    final resolvedWaitMinutes = _resolveWaitMinutes(trip, now);
    final resolvedTripMinutes = _resolveTripMinutes(trip, now);
    final resolvedDistanceKm = _resolveDistanceKm(trip);
    final hasExistingValues =
        existing != null &&
        (existing.totalMinutes > 0 ||
            existing.totalWaitMinutes > 0 ||
            existing.totalDistanceKm > 0);
    if (resolvedWaitMinutes == 0 &&
        resolvedTripMinutes == 0 &&
        resolvedDistanceKm == 0 &&
        hasExistingValues) {
      return;
    }
    if (resolvedWaitMinutes == 0 &&
        resolvedTripMinutes == 0 &&
        resolvedDistanceKm == 0 &&
        existing == null) {
      developer.log(
        'Metering final em falta para ${trip.id}. Sem dados suficientes.',
        name: 'TripMeteringTracker',
      );
      return;
    }
    final activeMultiplierId =
        _activeMultiplierId ?? _resolveFallbackMultiplierId(trip);
    final estimatedCostMinor = _estimateCost(
      trip,
      totalWaitMinutes: resolvedWaitMinutes,
      totalTripMinutes: resolvedTripMinutes,
      totalDistanceKm: resolvedDistanceKm,
    );
    final snapshot = TripMeteringSnapshot(
      totalMinutes: resolvedTripMinutes,
      totalWaitMinutes: resolvedWaitMinutes,
      totalDistanceKm: resolvedDistanceKm,
      estimatedCostMinor: estimatedCostMinor,
      activeMultiplierId: activeMultiplierId,
      lastUpdatedAt: now,
    );
    _isFinalizing = true;
    developer.log(
      'A persistir metering final ${trip.id}: '
      'min=${snapshot.totalMinutes}, espera=${snapshot.totalWaitMinutes}, '
      'km=${snapshot.totalDistanceKm.toStringAsFixed(3)}.',
      name: 'TripMeteringTracker',
    );
    _tripRepository
        .updateTripMeteringSnapshot(
          tripId: trip.id,
          snapshot: snapshot,
        )
        .then((_) {
          _lastPersistedSnapshot = snapshot;
          _lastPersistedSnapshotAt = now;
        })
        .catchError((error) {
          developer.log(
            'Erro ao persistir metering final ${trip.id}: $error',
            name: 'TripMeteringTracker',
          );
          _handleMeteringWriteFailure(error, trip.id);
        })
        .whenComplete(() {
          _isFinalizing = false;
        });
  }

  void _handleMeteringWriteFailure(Object? error, String tripId) {
    if (!_isPermissionDeniedError(error)) {
      return;
    }
    if (_meteringWriteBlockedByPermissions) {
      return;
    }
    _meteringWriteBlockedByPermissions = true;
    developer.log(
      'CRITICAL: writes de metering bloqueadas por regras para $tripId. '
      'A desativar novas tentativas para evitar backlog local.',
      name: 'TripMeteringTracker',
      level: 1000,
    );
  }

  bool _isPermissionDeniedError(Object? error) {
    if (error == null) {
      return false;
    }
    return error.toString().toLowerCase().contains('permission-denied');
  }

  int _computeWaitMinutes(DateTime now) {
    final waitStartedAt = _waitStartedAt;
    if (waitStartedAt == null) {
      return _initialWaitMinutes;
    }
    final elapsedMinutes = now.difference(waitStartedAt).inMinutes;
    return _initialWaitMinutes + math.max(0, elapsedMinutes);
  }

  int _computeTripMinutes(DateTime now) {
    final tripStartedAt = _tripStartedAt;
    if (tripStartedAt == null) {
      return _initialTripMinutes;
    }
    final elapsedMinutes = now.difference(tripStartedAt).inMinutes;
    return _initialTripMinutes + math.max(0, elapsedMinutes);
  }

  int _resolveWaitMinutes(Trip trip, DateTime now) {
    final computed = _computeWaitMinutes(now);
    if (computed > 0) {
      return computed;
    }
    final arrivedAt = trip.timestamps.arrivedAt;
    final startedAt =
        trip.timestamps.startedAt ??
        trip.timestamps.arrivedDestinationAt ??
        trip.timestamps.completedAt;
    if (arrivedAt == null || startedAt == null) {
      return _initialWaitMinutes;
    }
    final minutes = startedAt.difference(arrivedAt).inMinutes;
    return math.max(_initialWaitMinutes, math.max(0, minutes));
  }

  int _resolveTripMinutes(Trip trip, DateTime now) {
    final computed = _computeTripMinutes(now);
    if (computed > 0) {
      return computed;
    }
    final startedAt = trip.timestamps.startedAt;
    final finishedAt =
        trip.timestamps.arrivedDestinationAt ??
        trip.timestamps.completedAt ??
        now;
    if (startedAt == null) {
      return _initialTripMinutes;
    }
    final minutes = finishedAt.difference(startedAt).inMinutes;
    return math.max(_initialTripMinutes, math.max(0, minutes));
  }

  double _resolveDistanceKm(Trip trip) {
    final existing = trip.meteringSnapshot?.totalDistanceKm ?? 0;
    return math.max(existing, _totalDistanceKm);
  }

  String? _resolveFallbackMultiplierId(Trip trip) {
    final applied = trip.pricingSnapshot.appliedMultiplierId;
    if (applied != null && applied.isNotEmpty) {
      return applied;
    }
    if (trip.pricingSnapshot.multipliers.containsKey(trip.transportType.id)) {
      return trip.transportType.id;
    }
    return null;
  }

  int _estimateCost(
    Trip trip, {
    required int totalWaitMinutes,
    required int totalTripMinutes,
    required double totalDistanceKm,
  }) {
    final pricing = trip.pricingSnapshot;
    final base = pricing.baseMinor;
    final perKm = _calculateDistanceTierCharge(
      totalMeters: (totalDistanceKm * 1000).round(),
      tiers: pricing.resolvedDistanceTiers,
    );
    final perWaitMin = pricing.perWaitMinuteMinor * totalWaitMinutes;
    final multiplier =
        pricing.appliedMultiplierId != null || pricing.appliedMultiplier != 1.0
        ? pricing.appliedMultiplier
        : (_activeMultiplierId == null
              ? 1.0
              : pricing.multipliers[_activeMultiplierId] ?? 1.0);
    final subtotal = base + perKm + perWaitMin;
    return _pricingMultiplierMath.applyRoundHalfUp(
      amountMinor: subtotal,
      multiplier: multiplier,
    );
  }

  double _haversineKm(
    double startLat,
    double startLng,
    double endLat,
    double endLng,
  ) {
    const earthRadiusKm = 6371;
    final deltaLat = _toRadians(endLat - startLat);
    final deltaLng = _toRadians(endLng - startLng);
    final a =
        math.pow(math.sin(deltaLat / 2), 2) +
        math.cos(_toRadians(startLat)) *
            math.cos(_toRadians(endLat)) *
            math.pow(math.sin(deltaLng / 2), 2);
    final c = 2 * math.asin(math.sqrt(a));
    return earthRadiusKm * c;
  }

  double _toRadians(double degrees) {
    return degrees * (math.pi / 180);
  }

  void _resetTracking() {
    _tickTimer?.cancel();
    _tickTimer = null;
    _extensionTimer?.cancel();
    _extensionTimer = null;
    _trip = null;
    _lastState = null;
    _lastLocation = null;
    _waitStartedAt = null;
    _tripStartedAt = null;
    _initialWaitMinutes = 0;
    _initialTripMinutes = 0;
    _totalDistanceKm = 0;
    _activeMultiplierId = null;
    _lastPersistedSnapshot = null;
    _lastPersistedSnapshotAt = null;
    _isPersisting = false;
    _isFinalizing = false;
    _meteringWriteBlockedByPermissions = false;
  }

  void _cancelExtensionTimer() {
    _extensionTimer?.cancel();
    _extensionTimer = null;
  }
}
