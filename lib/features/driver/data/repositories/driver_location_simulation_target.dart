import '../../../trips/domain/entities/trip.dart';
import '../../../trips/domain/entities/trip_state.dart';

class DriverLocationSimulationTarget {
  const DriverLocationSimulationTarget({
    required this.tripId,
    required this.pickupLatitude,
    required this.pickupLongitude,
  });

  final String tripId;
  final double pickupLatitude;
  final double pickupLongitude;

  static DriverLocationSimulationTarget? fromTrip(Trip? trip) {
    if (trip == null) {
      return null;
    }
    switch (trip.state) {
      case TripState.driverAccepted:
      case TripState.driverEnRoute:
        return DriverLocationSimulationTarget(
          tripId: trip.id,
          pickupLatitude: trip.pickup.latitude,
          pickupLongitude: trip.pickup.longitude,
        );
      case TripState.driverArrived:
      case TripState.inTrip:
      case TripState.arrivedDestination:
      case TripState.extensionWindow:
      case TripState.requested:
      case TripState.driverAssignedWaitingAcceptance:
      case TripState.driverDeclined:
      case TripState.noDriversAvailable:
      case TripState.cancelledByClient:
      case TripState.cancelledByDriver:
      case TripState.noShow:
      case TripState.completed:
      case TripState.chargeApplied:
        return null;
    }
  }
}
