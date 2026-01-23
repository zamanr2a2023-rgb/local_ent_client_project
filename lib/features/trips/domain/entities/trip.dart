import 'trip_participants.dart';
import 'trip_pricing_snapshot.dart';
import 'trip_state.dart';
import 'trip_timestamps.dart';

class Trip {
  final String id;
  final TripState state;
  final TripParticipants participants;
  final TripPricingSnapshot pricingSnapshot;
  final TripTimestamps timestamps;

  const Trip({
    required this.id,
    required this.state,
    required this.participants,
    required this.pricingSnapshot,
    required this.timestamps,
  });
}
