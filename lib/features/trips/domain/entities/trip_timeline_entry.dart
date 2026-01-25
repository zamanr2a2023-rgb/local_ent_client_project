import 'trip_state.dart';

class TripTimelineEntry {
  final TripState state;
  final DateTime timestamp;

  const TripTimelineEntry({
    required this.state,
    required this.timestamp,
  });
}
