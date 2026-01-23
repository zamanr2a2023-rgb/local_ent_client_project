import 'trip_state.dart';

class TripEvent {
  final String id;
  final String tripId;
  final TripState fromState;
  final TripState toState;
  final String actorId;
  final DateTime? createdAt;

  const TripEvent({
    required this.id,
    required this.tripId,
    required this.fromState,
    required this.toState,
    required this.actorId,
    this.createdAt,
  });
}
