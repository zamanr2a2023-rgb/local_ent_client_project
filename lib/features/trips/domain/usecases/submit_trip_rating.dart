import 'dart:developer';

import '../entities/trip_rating.dart';
import '../repositories/trip_rating_repository.dart';

class SubmitTripRatingUseCase {
  SubmitTripRatingUseCase(this._repository);

  final TripRatingRepository _repository;

  Future<void> execute(TripRating rating) async {
    log(
      'Submitting rating for tripId=${rating.tripId}, rating=${rating.rating}.',
      name: 'SubmitTripRatingUseCase',
    );
    await _repository.submitRating(rating);
  }
}
