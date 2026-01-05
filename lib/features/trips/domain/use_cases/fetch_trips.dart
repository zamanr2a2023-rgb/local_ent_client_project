import 'dart:developer';

import '../entities/trip.dart';
import '../repositories/trips_repository.dart';

class FetchTripsUseCase {
  FetchTripsUseCase(this._repository);

  final TripsRepository _repository;

  Future<List<Trip>> execute({
    String? riderId,
    String? driverId,
  }) async {
    log(
      'Fetching trips with riderId=$riderId driverId=$driverId.',
      name: 'FetchTripsUseCase',
    );
    final trips = await _repository.fetchTrips();
    return trips.where((trip) {
      if (riderId != null && trip.riderId != riderId) {
        return false;
      }
      if (driverId != null && trip.driverId != driverId) {
        return false;
      }
      return true;
    }).toList(growable: false);
  }
}
