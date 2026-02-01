import 'dart:developer' as developer;

import '../entities/client_trip_filter.dart';
import '../entities/trip.dart';
import '../repositories/trip_repository.dart';

class GetClientTrips {
  GetClientTrips(this._tripRepository);

  final TripRepository _tripRepository;

  Future<List<Trip>> call({
    required String clientId,
    ClientTripFilter? filter,
  }) async {
    developer.log(
      'A obter viagens para o cliente $clientId.',
      name: 'GetClientTrips',
    );
    return _tripRepository.fetchTripsForClient(
      clientId: clientId,
      filter: filter,
    );
  }
}
