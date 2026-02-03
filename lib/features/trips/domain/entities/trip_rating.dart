class TripRating {
  final int stars;
  final String? feedback;
  final DateTime? createdAt;
  final String? clientId;

  const TripRating({
    required this.stars,
    this.feedback,
    this.createdAt,
    this.clientId,
  });
}
