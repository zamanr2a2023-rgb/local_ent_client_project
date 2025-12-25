enum TripRatingStatus {
  initial,
  ready,
  submitting,
  submitted,
  failure,
}

enum TripRatingFailureReason {
  submitFailed,
}

class TripRatingState {
  const TripRatingState({
    required this.status,
    this.rating,
    this.feedback = '',
    this.failureReason,
  });

  final TripRatingStatus status;
  final int? rating;
  final String feedback;
  final TripRatingFailureReason? failureReason;

  const TripRatingState.initial()
      : status = TripRatingStatus.initial,
        rating = null,
        feedback = '',
        failureReason = null;

  TripRatingState copyWith({
    TripRatingStatus? status,
    int? rating,
    String? feedback,
    TripRatingFailureReason? failureReason,
    bool clearFailure = false,
  }) {
    return TripRatingState(
      status: status ?? this.status,
      rating: rating ?? this.rating,
      feedback: feedback ?? this.feedback,
      failureReason: clearFailure ? null : failureReason ?? this.failureReason,
    );
  }
}
