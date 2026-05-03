import 'dart:math' as math;

import '../../../driver/domain/entities/driver_location.dart';
import '../../../trips/domain/entities/trip.dart';
import '../../../trips/domain/entities/trip_state.dart';

class CurrentTripMapDriverLocationResolver {
  const CurrentTripMapDriverLocationResolver({
    this.pickupSnapDistanceMeters = 80,
    this.stationarySpeedMetersPerSecond = 1,
  });

  final double pickupSnapDistanceMeters;
  final double stationarySpeedMetersPerSecond;

  DriverLocation? call({
    required Trip trip,
    required DriverLocation? location,
  }) {
    if (location == null || !_isPrePickupState(trip.state)) {
      return location;
    }
    final speed = location.speed;
    final isStationary =
        speed == null || speed <= stationarySpeedMetersPerSecond;
    if (!isStationary) {
      return location;
    }
    final distanceToPickup = _distanceMeters(
      startLatitude: location.latitude,
      startLongitude: location.longitude,
      endLatitude: trip.pickup.latitude,
      endLongitude: trip.pickup.longitude,
    );
    if (distanceToPickup > pickupSnapDistanceMeters) {
      return location;
    }
    return DriverLocation(
      latitude: trip.pickup.latitude,
      longitude: trip.pickup.longitude,
      updatedAt: location.updatedAt,
      lastUpdatedAt: location.lastUpdatedAt,
      heading: location.heading,
      speed: location.speed,
    );
  }

  bool shouldLogSnap({
    required DriverLocation? rawLocation,
    required DriverLocation? resolvedLocation,
  }) {
    if (rawLocation == null || resolvedLocation == null) {
      return false;
    }
    return rawLocation.latitude != resolvedLocation.latitude ||
        rawLocation.longitude != resolvedLocation.longitude;
  }

  bool _isPrePickupState(TripState state) {
    switch (state) {
      case TripState.requested:
      case TripState.driverAssignedWaitingAcceptance:
      case TripState.driverAccepted:
      case TripState.driverEnRoute:
      case TripState.driverDeclined:
        return true;
      case TripState.driverArrived:
      case TripState.inTrip:
      case TripState.arrivedDestination:
      case TripState.extensionWindow:
      case TripState.completed:
      case TripState.chargeApplied:
      case TripState.noDriversAvailable:
      case TripState.cancelledByClient:
      case TripState.cancelledByDriver:
      case TripState.noShow:
        return false;
    }
  }

  double _distanceMeters({
    required double startLatitude,
    required double startLongitude,
    required double endLatitude,
    required double endLongitude,
  }) {
    const earthRadiusMeters = 6371000.0;
    final deltaLatitude = _toRadians(endLatitude - startLatitude);
    final deltaLongitude = _toRadians(endLongitude - startLongitude);
    final a =
        math.pow(math.sin(deltaLatitude / 2), 2) +
        math.cos(_toRadians(startLatitude)) *
            math.cos(_toRadians(endLatitude)) *
            math.pow(math.sin(deltaLongitude / 2), 2);
    final c = 2 * math.asin(math.sqrt(a));
    return earthRadiusMeters * c;
  }

  double _toRadians(double degrees) {
    return degrees * (math.pi / 180);
  }
}
