import '../entities/trip_path_point.dart';

abstract class TripPathRepository {
  Future<void> appendTripPathPoint({
    required String tripId,
    required TripPathPoint point,
  });

  Future<List<TripPathPoint>> fetchTripPathPoints(String tripId);
}
