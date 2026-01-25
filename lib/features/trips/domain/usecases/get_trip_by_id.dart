import 'dart:developer' as developer;

import '../entities/trip.dart';
import '../repositories/trip_repository.dart';

class GetTripById {
  GetTripById(this._tripRepository);

  final TripRepository _tripRepository;

  Future<Trip?> call(String tripId) {
    developer.log(
      'A obter viagem $tripId.',
      name: 'GetTripById',
    );
    return _tripRepository.fetchTrip(tripId);
  }
}
