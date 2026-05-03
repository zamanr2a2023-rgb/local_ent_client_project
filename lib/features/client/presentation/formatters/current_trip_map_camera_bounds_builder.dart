import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../driver/domain/entities/driver_location.dart';
import '../../../trips/domain/entities/trip.dart';
import '../../../trips/domain/entities/trip_route_estimate.dart';
import '../../../trips/domain/entities/trip_route_segment.dart';
import '../../../trips/domain/entities/trip_route_segment_type.dart';
import '../../../trips/domain/entities/trip_state.dart';

class CurrentTripMapCameraBoundsBuilder {
  const CurrentTripMapCameraBoundsBuilder();

  LatLngBounds call({
    required Trip trip,
    required DriverLocation? driverLocation,
    required List<TripRouteEstimate> routes,
    required List<TripRouteSegment> segments,
  }) {
    final activeSegmentType = _activeSegmentType(trip.state);
    final points = <LatLng>[
      _activeTarget(trip, activeSegmentType),
      if (driverLocation != null)
        LatLng(driverLocation.latitude, driverLocation.longitude),
      for (var index = 0; index < routes.length; index += 1)
        if (_matchesActiveSegment(index, segments, activeSegmentType))
          for (final point in routes[index].polylinePoints)
            LatLng(point.latitude, point.longitude),
    ];

    return _buildBounds(points);
  }

  LatLng _activeTarget(Trip trip, TripRouteSegmentType activeSegmentType) {
    if (activeSegmentType == TripRouteSegmentType.driverToPickup) {
      return LatLng(trip.pickup.latitude, trip.pickup.longitude);
    }
    return LatLng(trip.destination.latitude, trip.destination.longitude);
  }

  TripRouteSegmentType _activeSegmentType(TripState state) {
    if (_isPrePickupState(state)) {
      return TripRouteSegmentType.driverToPickup;
    }
    return TripRouteSegmentType.driverToDestination;
  }

  bool _matchesActiveSegment(
    int index,
    List<TripRouteSegment> segments,
    TripRouteSegmentType activeSegmentType,
  ) {
    return index < segments.length && segments[index].type == activeSegmentType;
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

  LatLngBounds _buildBounds(List<LatLng> points) {
    var minLat = points.first.latitude;
    var maxLat = points.first.latitude;
    var minLng = points.first.longitude;
    var maxLng = points.first.longitude;
    for (var index = 1; index < points.length; index += 1) {
      final point = points[index];
      if (point.latitude < minLat) {
        minLat = point.latitude;
      }
      if (point.latitude > maxLat) {
        maxLat = point.latitude;
      }
      if (point.longitude < minLng) {
        minLng = point.longitude;
      }
      if (point.longitude > maxLng) {
        maxLng = point.longitude;
      }
    }
    if (minLat == maxLat) {
      minLat -= 0.0005;
      maxLat += 0.0005;
    }
    if (minLng == maxLng) {
      minLng -= 0.0005;
      maxLng += 0.0005;
    }
    return LatLngBounds(
      southwest: LatLng(minLat, minLng),
      northeast: LatLng(maxLat, maxLng),
    );
  }
}
