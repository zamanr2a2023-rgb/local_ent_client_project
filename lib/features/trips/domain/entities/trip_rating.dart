class TripRating {
  const TripRating({
    required this.tripId,
    required this.rating,
    this.feedback,
    required this.submittedAt,
  });

  final String tripId;
  final int rating;
  final String? feedback;
  final DateTime submittedAt;
}
