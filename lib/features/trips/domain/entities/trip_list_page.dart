import 'trip.dart';

class TripListPage {
  const TripListPage({
    required this.trips,
    required this.hasMore,
    required this.nextCursorTripId,
  });

  final List<Trip> trips;
  final bool hasMore;
  final String? nextCursorTripId;
}
