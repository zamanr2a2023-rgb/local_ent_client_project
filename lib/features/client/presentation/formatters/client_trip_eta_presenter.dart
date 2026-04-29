import 'package:intl/intl.dart';

import '../../../trips/domain/entities/trip_route_estimate.dart';
import '../../../trips/domain/entities/trip_route_segment_type.dart';
import '../../../trips/domain/entities/trip_state.dart';
import '../providers/current_trip_route_provider.dart';

class ClientTripEtaPresenter {
  const ClientTripEtaPresenter();

  String? present({
    required TripState state,
    required bool hasAssignedDriver,
    required CurrentTripRouteState routeState,
    required String locale,
    required ClientTripEtaCopy copy,
  }) {
    if (!hasAssignedDriver) {
      return null;
    }
    final target = _targetForState(state);
    if (target == null) {
      return null;
    }
    final route = _routeForTarget(routeState, target);
    if (route != null) {
      return target.formatReady(copy, _formatMinutes(route, locale));
    }
    if (routeState.isLoading) {
      return target.loadingCopy(copy);
    }
    return target.unavailableCopy(copy);
  }

  _ClientTripEtaTarget? _targetForState(TripState state) {
    switch (state) {
      case TripState.driverAssignedWaitingAcceptance:
      case TripState.driverAccepted:
      case TripState.driverEnRoute:
        return _ClientTripEtaTarget.pickup;
      case TripState.inTrip:
        return _ClientTripEtaTarget.destination;
      case TripState.requested:
      case TripState.driverDeclined:
      case TripState.driverArrived:
      case TripState.arrivedDestination:
      case TripState.extensionWindow:
      case TripState.noDriversAvailable:
      case TripState.cancelledByClient:
      case TripState.cancelledByDriver:
      case TripState.noShow:
      case TripState.completed:
      case TripState.chargeApplied:
        return null;
    }
  }

  TripRouteEstimate? _routeForTarget(
    CurrentTripRouteState routeState,
    _ClientTripEtaTarget target,
  ) {
    final segmentType = target.segmentType;
    for (var index = 0; index < routeState.segments.length; index += 1) {
      if (routeState.segments[index].type == segmentType &&
          index < routeState.routes.length) {
        return routeState.routes[index];
      }
    }
    return null;
  }

  String _formatMinutes(TripRouteEstimate route, String locale) {
    final minutes = route.durationMinutes < 1 ? 1 : route.durationMinutes;
    return NumberFormat.decimalPattern(locale).format(minutes);
  }
}

class ClientTripEtaCopy {
  const ClientTripEtaCopy({
    required this.pickupReady,
    required this.pickupLoading,
    required this.pickupUnavailable,
    required this.destinationReady,
    required this.destinationLoading,
    required this.destinationUnavailable,
  });

  final String Function(String minutes) pickupReady;
  final String pickupLoading;
  final String pickupUnavailable;
  final String Function(String minutes) destinationReady;
  final String destinationLoading;
  final String destinationUnavailable;
}

enum _ClientTripEtaTarget {
  pickup,
  destination
  ;

  TripRouteSegmentType get segmentType {
    switch (this) {
      case _ClientTripEtaTarget.pickup:
        return TripRouteSegmentType.driverToPickup;
      case _ClientTripEtaTarget.destination:
        return TripRouteSegmentType.driverToDestination;
    }
  }

  String formatReady(ClientTripEtaCopy copy, String minutes) {
    switch (this) {
      case _ClientTripEtaTarget.pickup:
        return copy.pickupReady(minutes);
      case _ClientTripEtaTarget.destination:
        return copy.destinationReady(minutes);
    }
  }

  String loadingCopy(ClientTripEtaCopy copy) {
    switch (this) {
      case _ClientTripEtaTarget.pickup:
        return copy.pickupLoading;
      case _ClientTripEtaTarget.destination:
        return copy.destinationLoading;
    }
  }

  String unavailableCopy(ClientTripEtaCopy copy) {
    switch (this) {
      case _ClientTripEtaTarget.pickup:
        return copy.pickupUnavailable;
      case _ClientTripEtaTarget.destination:
        return copy.destinationUnavailable;
    }
  }
}
