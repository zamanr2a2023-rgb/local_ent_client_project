import 'dart:developer' as developer;

import '../entities/trip_route_point.dart';
import '../entities/trip_route_segment.dart';
import '../entities/trip_state.dart';

class BuildTripTrackingSegments {
  const BuildTripTrackingSegments();

  List<TripRouteSegment> call({
    required TripState state,
    required TripRoutePoint pickup,
    required TripRoutePoint destination,
    TripRoutePoint? driverLocation,
  }) {
    final segments = <TripRouteSegment>[];
    final isPrePickup = _isPrePickupState(state);
    if (isPrePickup) {
      if (driverLocation != null) {
        segments.add(
          TripRouteSegment(
            origin: driverLocation,
            destination: pickup,
          ),
        );
      }
      segments.add(
        TripRouteSegment(
          origin: pickup,
          destination: destination,
        ),
      );
    } else if (driverLocation != null) {
      segments.add(
        TripRouteSegment(
          origin: driverLocation,
          destination: destination,
        ),
      );
    } else {
      segments.add(
        TripRouteSegment(
          origin: pickup,
          destination: destination,
        ),
      );
    }
    developer.log(
      'Segmentos de acompanhamento calculados: ${segments.length}.',
      name: 'BuildTripTrackingSegments',
    );
    return segments;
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
        return false;
    }
  }
}
