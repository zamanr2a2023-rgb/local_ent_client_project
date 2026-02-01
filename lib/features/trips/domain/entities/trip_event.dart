import 'trip_state.dart';
import 'trip_event_type.dart';

class TripEvent {
  final String id;
  final String tripId;
  final TripState fromState;
  final TripState toState;
  final String actorId;
  final DateTime? createdAt;
  final TripEventType type;
  final Map<String, dynamic> metadata;

  const TripEvent({
    required this.id,
    required this.tripId,
    required this.fromState,
    required this.toState,
    required this.actorId,
    this.createdAt,
    this.type = TripEventType.stateTransition,
    this.metadata = const {},
  });
}
