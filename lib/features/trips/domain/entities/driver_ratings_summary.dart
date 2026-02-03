import 'driver_trip_rating.dart';

class DriverRatingsSummary {
  final double averageStars;
  final int totalRatings;
  final List<DriverTripRating> ratings;

  const DriverRatingsSummary({
    required this.averageStars,
    required this.totalRatings,
    required this.ratings,
  });
}
