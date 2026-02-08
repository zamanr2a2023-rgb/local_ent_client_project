import 'dart:developer' as developer;

import '../exceptions/trip_rating_exceptions.dart';
import '../repositories/trip_repository.dart';

class SubmitTripRating {
  SubmitTripRating(this._repository);

  final TripRepository _repository;

  Future<void> call({
    required String tripId,
    required int stars,
    String? feedback,
    required String clientId,
  }) async {
    if (stars < 1 || stars > 5) {
      throw TripRatingInvalidStarsException(stars);
    }
    if (clientId.trim().isEmpty) {
      throw const TripRatingMissingClientException();
    }
    developer.log(
      'A submeter avaliação da viagem $tripId com $stars estrelas.',
      name: 'SubmitTripRating',
      level: 1000,
    );
    await _repository.submitTripRating(
      tripId: tripId,
      stars: stars,
      feedback: feedback,
      clientId: clientId,
    );
  }
}
