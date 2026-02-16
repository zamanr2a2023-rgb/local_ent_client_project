import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../driver/domain/entities/driver_location.dart';
import '../../../trips/domain/entities/geo_bounds.dart';
import '../../../trips/domain/entities/trip.dart';
import '../../../trips/domain/entities/trip_route_estimate.dart';
import '../../../trips/domain/entities/trip_route_point.dart';
import '../../../trips/domain/entities/trip_route_segment.dart';
import '../../../trips/domain/entities/trip_route_segment_type.dart';
import '../../../trips/application/providers/trips_domain_providers.dart';
import '../../../trips/domain/usecases/build_trip_tracking_segments.dart';
import '../../../trips/domain/usecases/calculate_route_bounds.dart';
import '../../../trips/domain/usecases/get_trip_route.dart';
import '../../../trips/domain/usecases/merge_geo_bounds.dart';
import '../../../trips/domain/usecases/should_request_route_update.dart';
import '../../../trips/presentation/providers/current_trip_provider.dart';
import 'current_trip_driver_location_provider.dart';

class CurrentTripRouteState {
  const CurrentTripRouteState({
    this.isLoading = false,
    this.errorMessage,
    this.routes = const [],
    this.segments = const [],
    this.routeBounds,
  });

  final bool isLoading;
  final String? errorMessage;
  final List<TripRouteEstimate> routes;
  final List<TripRouteSegment> segments;
  final GeoBounds? routeBounds;

  CurrentTripRouteState copyWith({
    bool? isLoading,
    String? errorMessage,
    List<TripRouteEstimate>? routes,
    List<TripRouteSegment>? segments,
    GeoBounds? routeBounds,
  }) {
    return CurrentTripRouteState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      routes: routes ?? this.routes,
      segments: segments ?? this.segments,
      routeBounds: routeBounds,
    );
  }
}

class CurrentTripRouteController extends StateNotifier<CurrentTripRouteState> {
  CurrentTripRouteController({
    required GetTripRoute getTripRoute,
    required CalculateRouteBounds calculateRouteBounds,
    required MergeGeoBounds mergeGeoBounds,
    required BuildTripTrackingSegments buildTripTrackingSegments,
    required ShouldRequestRouteUpdate shouldRequestRouteUpdate,
  }) : _getTripRoute = getTripRoute,
       _calculateRouteBounds = calculateRouteBounds,
       _mergeGeoBounds = mergeGeoBounds,
       _buildTripTrackingSegments = buildTripTrackingSegments,
       _shouldRequestRouteUpdate = shouldRequestRouteUpdate,
       super(const CurrentTripRouteState());

  final GetTripRoute _getTripRoute;
  final CalculateRouteBounds _calculateRouteBounds;
  final MergeGeoBounds _mergeGeoBounds;
  final BuildTripTrackingSegments _buildTripTrackingSegments;
  final ShouldRequestRouteUpdate _shouldRequestRouteUpdate;

  static const Duration _minRouteInterval = Duration(seconds: 20);
  static const double _minRouteDistanceMeters = 40;

  String? _cachedPickupRouteKey;
  TripRouteEstimate? _cachedPickupRoute;
  TripRoutePoint? _lastPickup;
  TripRoutePoint? _lastDestination;
  TripRoutePoint? _lastRoutedOrigin;
  DateTime? _lastRoutedAt;
  String? _lastTripKey;

  Future<void> loadRoute({
    required Trip? trip,
    required DriverLocation? driverLocation,
  }) async {
    if (!_isInForeground()) {
      return;
    }
    if (trip == null) {
      _lastTripKey = null;
      _lastRoutedAt = null;
      _lastRoutedOrigin = null;
      state = const CurrentTripRouteState();
      return;
    }
    final tripKey = '${trip.id}:${trip.state.name}';
    if (_lastTripKey != tripKey) {
      _lastTripKey = tripKey;
      _lastRoutedAt = null;
      _lastRoutedOrigin = null;
    }
    final now = DateTime.now();
    final currentOrigin = driverLocation == null
        ? null
        : TripRoutePoint(
            latitude: driverLocation.latitude,
            longitude: driverLocation.longitude,
          );
    if (currentOrigin == null) {
      if (state.routes.isNotEmpty) {
        developer.log(
          'Localização do motorista indisponível. A manter rota atual.',
          name: 'CurrentTripRouteController',
        );
      } else {
        developer.log(
          'Localização do motorista indisponível. A aguardar antes de calcular rota.',
          name: 'CurrentTripRouteController',
        );
      }
      return;
    }
    final decision = _shouldRequestRouteUpdate(
      now: now,
      lastRoutedAt: _lastRoutedAt,
      lastOrigin: _lastRoutedOrigin,
      currentOrigin: currentOrigin,
      minInterval: _minRouteInterval,
      minDistanceMeters: _minRouteDistanceMeters,
    );
    if (!decision.shouldRequest) {
      developer.log(
        'Atualização de rota ignorada por throttling '
        '(tempo: ${_formatElapsed(decision.elapsed)}, '
        'distância: ${_formatDistance(decision.distanceMeters)}).',
        name: 'CurrentTripRouteController',
      );
      return;
    }
    _lastRoutedAt = now;
    _lastRoutedOrigin = currentOrigin;
    state = state.copyWith(isLoading: true, errorMessage: null);
    developer.log(
      'A carregar rota de acompanhamento para a viagem ${trip.id}.',
      name: 'CurrentTripRouteController',
    );
    try {
      final pickup = TripRoutePoint(
        latitude: trip.pickup.latitude,
        longitude: trip.pickup.longitude,
      );
      final destination = TripRoutePoint(
        latitude: trip.destination.latitude,
        longitude: trip.destination.longitude,
      );
      _lastPickup = pickup;
      _lastDestination = destination;
      final segments = _buildTripTrackingSegments(
        state: trip.state,
        pickup: pickup,
        destination: destination,
        driverLocation: driverLocation == null
            ? null
            : TripRoutePoint(
                latitude: driverLocation.latitude,
                longitude: driverLocation.longitude,
              ),
      );
      if (segments.isEmpty) {
        developer.log(
          'Sem segmentos de acompanhamento disponíveis para a viagem '
          '${trip.id}.',
          name: 'CurrentTripRouteController',
        );
        state = state.copyWith(
          isLoading: false,
          routes: const [],
          segments: const [],
          routeBounds: null,
        );
        return;
      }
      final routes = <TripRouteEstimate>[];
      for (final segment in segments) {
        final route = await _getRouteWithCache(segment);
        routes.add(route);
      }
      final boundsList = routes
          .where((route) => route.polylinePoints.isNotEmpty)
          .map((route) => _calculateRouteBounds(route))
          .toList();
      final mergedBounds = _mergeGeoBounds(boundsList);
      state = state.copyWith(
        isLoading: false,
        routes: routes,
        segments: segments,
        routeBounds: mergedBounds,
      );
      developer.log(
        'Rota de acompanhamento pronta (segmentos: ${segments.length}).',
        name: 'CurrentTripRouteController',
      );
    } catch (error, stackTrace) {
      developer.log(
        'Erro ao carregar rota de acompanhamento: $error',
        name: 'CurrentTripRouteController',
        stackTrace: stackTrace,
      );
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Não foi possível carregar a rota. Tenta novamente.',
        routes: const [],
        segments: const [],
        routeBounds: null,
      );
    }
  }

  bool _isInForeground() {
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    return lifecycle == null || lifecycle == AppLifecycleState.resumed;
  }

  Future<TripRouteEstimate> _getRouteWithCache(
    TripRouteSegment segment,
  ) async {
    final key = _routeKey(segment.origin, segment.destination);
    if (_samePoint(segment.origin, segment.destination)) {
      return TripRouteEstimate(
        distanceKm: 0,
        durationMinutes: 0,
        polylinePoints: [
          TripRoutePoint(
            latitude: segment.origin.latitude,
            longitude: segment.origin.longitude,
          ),
        ],
        isFallback: true,
      );
    }
    if (_isPickupToDestination(segment) &&
        _cachedPickupRoute != null &&
        _cachedPickupRouteKey == key) {
      return _cachedPickupRoute!;
    }
    final route = await _getTripRoute(
      origin: segment.origin,
      destination: segment.destination,
    );
    if (_isPickupToDestination(segment)) {
      _cachedPickupRouteKey = key;
      _cachedPickupRoute = route;
    }
    return route;
  }

  bool _isPickupToDestination(TripRouteSegment segment) {
    if (segment.type == TripRouteSegmentType.pickupToDestination) {
      return true;
    }
    final pickup = _lastPickup;
    final destination = _lastDestination;
    if (pickup == null || destination == null) {
      return false;
    }
    return _samePoint(segment.origin, pickup) &&
        _samePoint(segment.destination, destination);
  }

  String _routeKey(TripRoutePoint origin, TripRoutePoint destination) {
    return '${origin.latitude.toStringAsFixed(5)},'
        '${origin.longitude.toStringAsFixed(5)}->'
        '${destination.latitude.toStringAsFixed(5)},'
        '${destination.longitude.toStringAsFixed(5)}';
  }

  bool _samePoint(TripRoutePoint first, TripRoutePoint second) {
    return first.latitude == second.latitude &&
        first.longitude == second.longitude;
  }

  String _formatElapsed(Duration? elapsed) {
    if (elapsed == null) {
      return 'sem histórico';
    }
    return '${elapsed.inSeconds}s';
  }

  String _formatDistance(double? distanceMeters) {
    if (distanceMeters == null) {
      return 'indisponível';
    }
    return '${distanceMeters.toStringAsFixed(1)}m';
  }
}

final currentTripRouteProvider =
    StateNotifierProvider.autoDispose<
      CurrentTripRouteController,
      CurrentTripRouteState
    >((ref) {
      final controller = CurrentTripRouteController(
        getTripRoute: ref.watch(getTripRouteProvider),
        calculateRouteBounds: ref.watch(calculateRouteBoundsProvider),
        mergeGeoBounds: ref.watch(mergeGeoBoundsProvider),
        buildTripTrackingSegments: ref.watch(buildTripTrackingSegmentsProvider),
        shouldRequestRouteUpdate: ref.watch(shouldRequestRouteUpdateProvider),
      );
      ref.listen<Trip?>(currentTripProvider, (previous, next) {
        unawaited(
          controller.loadRoute(
            trip: next,
            driverLocation: ref
                .read(currentTripDriverLocationProvider)
                .asData
                ?.value,
          ),
        );
      });
      ref.listen<AsyncValue<DriverLocation?>>(
        currentTripDriverLocationProvider,
        (previous, next) {
          final trip = ref.read(currentTripProvider);
          if (trip == null) {
            return;
          }
          next.when(
            data: (location) {
              unawaited(
                controller.loadRoute(
                  trip: trip,
                  driverLocation: location,
                ),
              );
            },
            loading: () {},
            error: (error, stackTrace) {
              developer.log(
                'Erro ao acompanhar localização do motorista: $error',
                name: 'CurrentTripRouteProvider',
                stackTrace: stackTrace,
              );
            },
          );
        },
      );
      return controller;
    });
