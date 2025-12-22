import 'dart:developer';

import '../entities/trip.dart';
import '../repositories/trips_repository.dart';

class WatchTripUseCase {
  WatchTripUseCase(this._repository);

  final TripsRepository _repository;

  Stream<Trip> execute(String tripId) {
    log('Watching tripId=$tripId.', name: 'WatchTripUseCase');
    return _repository.watchTrip(tripId).handleError(
      (error, stackTrace) {
        log(
          'Trip stream failed for tripId=$tripId.',
          name: 'WatchTripUseCase',
          error: error,
          stackTrace: stackTrace,
        );
      },
    );
  }
}
