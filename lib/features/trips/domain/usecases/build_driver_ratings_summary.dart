import '../entities/driver_ratings_summary.dart';
import '../entities/driver_trip_rating.dart';
import '../entities/trip.dart';

class BuildDriverRatingsSummary {
  const BuildDriverRatingsSummary();

  DriverRatingsSummary call(List<Trip> trips) {
    final ratings = <DriverTripRating>[];
    var totalStars = 0;
    for (final trip in trips) {
      final rating = trip.rating;
      if (rating == null) {
        continue;
      }
      ratings.add(
        DriverTripRating(
          tripId: trip.id,
          rating: rating,
          tripDate: trip.timestamps.completedAt ?? rating.createdAt,
          clientName: trip.participants.clientSummary?.displayName,
        ),
      );
      totalStars += rating.stars;
    }
    ratings.sort((a, b) {
      final aDate = a.tripDate;
      final bDate = b.tripDate;
      if (aDate == null && bDate == null) {
        return 0;
      }
      if (aDate == null) {
        return 1;
      }
      if (bDate == null) {
        return -1;
      }
      return bDate.compareTo(aDate);
    });
    final totalRatings = ratings.length;
    final averageStars = totalRatings == 0
        ? 0.0
        : totalStars / totalRatings;
    return DriverRatingsSummary(
      averageStars: averageStars,
      totalRatings: totalRatings,
      ratings: ratings,
    );
  }
}
