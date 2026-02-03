class TripRatingInvalidStarsException implements Exception {
  const TripRatingInvalidStarsException(this.stars);

  final int stars;

  @override
  String toString() {
    return 'TripRatingInvalidStarsException(stars: $stars)';
  }
}

class TripRatingMissingClientException implements Exception {
  const TripRatingMissingClientException();

  @override
  String toString() {
    return 'TripRatingMissingClientException()';
  }
}
