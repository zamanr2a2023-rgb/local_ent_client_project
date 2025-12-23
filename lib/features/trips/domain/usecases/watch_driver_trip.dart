import 'dart:developer';

import '../entities/trip.dart';
import '../repositories/trips_repository.dart';

class WatchDriverTripUseCase {
  WatchDriverTripUseCase(this._repository);

  final TripsRepository _repository;

  Stream<Trip?> execute(String driverId) {
    log(
      'Watching active trip for driverId=$driverId.',
      name: 'WatchDriverTripUseCase',
    );
    return _repository.watchDriverTrip(driverId);
  }
}
