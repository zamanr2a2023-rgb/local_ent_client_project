import 'dart:developer';

import '../entities/trip.dart';
import '../repositories/trips_repository.dart';

class WatchDriverRequestsUseCase {
  WatchDriverRequestsUseCase(this._repository);

  final TripsRepository _repository;

  Stream<List<Trip>> execute(String driverId) {
    log(
      'Watching requested trips for driverId=$driverId.',
      name: 'WatchDriverRequestsUseCase',
    );
    return _repository.watchDriverRequests(driverId);
  }
}
