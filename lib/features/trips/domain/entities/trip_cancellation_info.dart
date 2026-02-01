import 'trip_cancellation_actor.dart';
import 'trip_cancellation_type.dart';

class TripCancellationInfo {
  final TripCancellationActor actor;
  final TripCancellationType type;
  final String? reason;
  final int feeCents;

  const TripCancellationInfo({
    required this.actor,
    required this.type,
    required this.feeCents,
    this.reason,
  });
}
