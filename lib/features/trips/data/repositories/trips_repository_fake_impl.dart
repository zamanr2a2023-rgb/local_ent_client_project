import 'dart:async';
import 'dart:developer';

import '../../../../core/error/failure.dart';
import '../../domain/config/trip_pricing_config.dart';
import '../../domain/entities/fare_estimate.dart';
import '../../domain/entities/lat_lng.dart';
import '../../domain/entities/trip.dart';
import '../../domain/repositories/trips_repository.dart';
import '../datasources/google_routing_datasource.dart';

class TripsRepositoryFakeImpl implements TripsRepository {
  TripsRepositoryFakeImpl(this._routingDataSource);

  final GoogleRoutingDataSource _routingDataSource;
  final Map<String, Trip> _trips = {};
  final Map<String, StreamController<Trip>> _tripControllers = {};
  final Map<String, StreamController<Trip?>> _driverTripControllers = {};
  final Map<String, StreamController<List<Trip>>> _driverRequestControllers =
      {};

  @override
  Future<FareEstimate> estimateFare({
    required LatLngEntity pickup,
    required LatLngEntity destination,
    required String driverId,
  }) async {
    log('Estimating fare for driverId=$driverId.', name: 'TripsRepository');
    final (distanceKm, durationMinutes) = await _routingDataSource
        .fetchDistanceAndDuration(pickup, destination);
    final price =
        TripPricingConfig.baseFare + distanceKm * TripPricingConfig.ratePerKm;
    log(
      'Fare estimated: distance=${distanceKm.toStringAsFixed(2)}km, '
      'duration=${durationMinutes.toStringAsFixed(1)}min, '
      'price=$price.',
      name: 'TripsRepository',
    );
    return FareEstimate(
      distanceKm: distanceKm,
      durationMinutes: durationMinutes.round(),
      price: price,
    );
  }

  @override
  Future<Trip> requestTrip({
    required String clientId,
    required String driverId,
    required LatLngEntity pickup,
    required LatLngEntity destination,
    required FareEstimate fareEstimate,
  }) async {
    final tripId = 'trip-${DateTime.now().millisecondsSinceEpoch}';
    final trip = Trip(
      id: tripId,
      clientId: clientId,
      driverId: driverId,
      pickup: pickup,
      destination: destination,
      status: TripStatus.requested,
      estimatedPrice: fareEstimate.price,
      distanceKm: fareEstimate.distanceKm,
      durationMinutes: fareEstimate.durationMinutes,
      createdAt: DateTime.now(),
    );
    _trips[tripId] = trip;
    _emitTrip(trip);
    _emitDriverTrip(trip);
    _emitDriverRequests(trip.driverId);
    log(
      'Trip requested: $tripId for driverId=$driverId.',
      name: 'TripsRepository',
    );
    return trip;
  }

  @override
  Stream<Trip> watchTrip(String tripId) {
    final controller = _tripControllers.putIfAbsent(
      tripId,
      () => StreamController<Trip>.broadcast(),
    );
    final trip = _trips[tripId];
    if (trip != null) {
      controller.add(trip);
    }
    log('Watching trip updates for $tripId.', name: 'TripsRepository');
    return controller.stream;
  }

  @override
  Stream<Trip?> watchDriverTrip(String driverId) {
    final controller = _driverTripControllers.putIfAbsent(
      driverId,
      () => StreamController<Trip?>.broadcast(),
    );
    final matchingTrips = _trips.values
        .where((candidate) => candidate.driverId == driverId)
        .toList(growable: false);
    final trip = matchingTrips.isEmpty ? null : matchingTrips.first;
    if (trip != null) {
      scheduleMicrotask(() {
        if (!controller.isClosed) {
          controller.add(trip);
        }
      });
    }
    log('Watching driver trip updates for $driverId.', name: 'TripsRepository');
    return controller.stream;
  }

  @override
  Stream<List<Trip>> watchDriverRequests(String driverId) {
    final controller = _driverRequestControllers.putIfAbsent(
      driverId,
      () => StreamController<List<Trip>>.broadcast(),
    );
    scheduleMicrotask(() {
      if (!controller.isClosed) {
        controller.add(_requestedTripsForDriver(driverId));
      }
    });
    log(
      'Watching driver request updates for $driverId.',
      name: 'TripsRepository',
    );
    return controller.stream;
  }

  @override
  Future<void> updateTripStatus(String tripId, TripStatus status) async {
    final existing = _trips[tripId];
    if (existing == null) {
      throw Failure('Trip not found.', code: tripId);
    }
    final updated = Trip(
      id: existing.id,
      clientId: existing.clientId,
      driverId: existing.driverId,
      pickup: existing.pickup,
      destination: existing.destination,
      status: status,
      estimatedPrice: existing.estimatedPrice,
      distanceKm: existing.distanceKm,
      durationMinutes: existing.durationMinutes,
      createdAt: existing.createdAt,
    );
    _trips[tripId] = updated;
    _emitTrip(updated);
    _emitDriverTrip(updated);
    _emitDriverRequests(updated.driverId);
    log('Trip $tripId updated to status=$status.', name: 'TripsRepository');
  }

  @override
  Future<List<LatLngEntity>> fetchRoutePolyline({
    required LatLngEntity pickup,
    required LatLngEntity destination,
  }) async {
    log(
      'Fetching route polyline for pickup=${pickup.latitude},${pickup.longitude} '
      'destination=${destination.latitude},${destination.longitude}.',
      name: 'TripsRepository',
    );
    final points = await _routingDataSource.fetchRoutePolyline(
      pickup,
      destination,
    );
    return points
        .map(
          (point) => LatLngEntity(
            latitude: point.latitude,
            longitude: point.longitude,
          ),
        )
        .toList();
  }

  void _emitTrip(Trip trip) {
    final controller = _tripControllers.putIfAbsent(
      trip.id,
      () => StreamController<Trip>.broadcast(),
    );
    controller.add(trip);
  }

  void _emitDriverTrip(Trip trip) {
    final controller = _driverTripControllers.putIfAbsent(
      trip.driverId,
      () => StreamController<Trip?>.broadcast(),
    );
    if (trip.status == TripStatus.completed ||
        trip.status == TripStatus.cancelled) {
      controller.add(null);
      return;
    }
    controller.add(trip);
  }

  void _emitDriverRequests(String driverId) {
    final controller = _driverRequestControllers.putIfAbsent(
      driverId,
      () => StreamController<List<Trip>>.broadcast(),
    );
    controller.add(_requestedTripsForDriver(driverId));
  }

  List<Trip> _requestedTripsForDriver(String driverId) {
    return _trips.values
        .where(
          (trip) =>
              trip.driverId == driverId && trip.status == TripStatus.requested,
        )
        .toList(growable: false);
  }
}
