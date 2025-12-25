import 'dart:developer';

import '../../domain/entities/trip_rating.dart';
import '../../domain/repositories/trip_rating_repository.dart';

class TripRatingRepositoryFakeImpl implements TripRatingRepository {
  final Map<String, TripRating> _ratings = {};

  @override
  Future<void> submitRating(TripRating rating) async {
    _ratings[rating.tripId] = rating;
    log(
      'Rating stored for tripId=${rating.tripId}.',
      name: 'TripRatingRepository',
    );
  }
}
