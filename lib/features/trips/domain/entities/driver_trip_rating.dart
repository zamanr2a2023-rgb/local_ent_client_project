import 'trip_rating.dart';

class DriverTripRating {
  final String tripId;
  final TripRating rating;
  final DateTime? tripDate;
  final String? clientName;

  const DriverTripRating({
    required this.tripId,
    required this.rating,
    this.tripDate,
    this.clientName,
  });
}
