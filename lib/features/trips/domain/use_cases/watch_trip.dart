import 'dart:developer';

import '../entities/trip.dart';
import '../repositories/trips_repository.dart';

class WatchTripUseCase {
  WatchTripUseCase(this._repository);

  final TripsRepository _repository;

  Stream<Trip> execute(String tripId) {
    log('Trip watch started for tripId=$tripId.', name: 'WatchTripUseCase');
    return _repository.watchTrip(tripId: tripId);
  }
}
