import '../../domain/entities/lat_lng.dart';
import '../../domain/entities/trip.dart';
import 'trip_failure_reason.dart';

sealed class TripEvent {
  const TripEvent();
}

class TripEstimateRequested extends TripEvent {
  const TripEstimateRequested({
    required this.pickup,
    required this.destination,
    required this.driverId,
  });

  final LatLngEntity pickup;
  final LatLngEntity destination;
  final String driverId;
}

class TripRequested extends TripEvent {
  const TripRequested({
    required this.clientId,
    required this.driverId,
    required this.pickup,
    required this.destination,
  });

  final String clientId;
  final String driverId;
  final LatLngEntity pickup;
  final LatLngEntity destination;
}

class TripWatchStarted extends TripEvent {
  const TripWatchStarted(this.tripId);

  final String tripId;
}

class TripStatusUpdated extends TripEvent {
  const TripStatusUpdated({
    required this.tripId,
    required this.status,
  });

  final String tripId;
  final TripStatus status;
}

class TripCancelled extends TripEvent {
  const TripCancelled(this.tripId);

  final String tripId;
}

class TripWatchUpdated extends TripEvent {
  const TripWatchUpdated(this.trip);

  final Trip trip;
}

class TripWatchFailed extends TripEvent {
  const TripWatchFailed(this.reason);

  final TripFailureReason reason;
}

class TripCompletionHandled extends TripEvent {
  const TripCompletionHandled();
}
