import '../../domain/entities/trip.dart';

class TripCompletionRouteArgs {
  const TripCompletionRouteArgs({
    required this.tripId,
    this.snapshot,
  });

  final String tripId;
  final Trip? snapshot;
}
