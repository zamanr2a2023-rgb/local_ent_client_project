import '../entities/trip_rating.dart';

abstract class TripRatingRepository {
  Future<void> submitRating(TripRating rating);
}
