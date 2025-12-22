import 'dart:developer';

import '../entities/fare_estimate.dart';
import '../entities/lat_lng.dart';
import '../entities/trip.dart';
import '../repositories/trips_repository.dart';

class RequestTripUseCase {
  RequestTripUseCase(this._repository);

  final TripsRepository _repository;

  Future<Trip> execute({
    required String clientId,
    required String driverId,
    required LatLngEntity pickup,
    required LatLngEntity destination,
    required FareEstimate fareEstimate,
  }) {
    log(
      'Requesting trip for clientId=$clientId, driverId=$driverId.',
      name: 'RequestTripUseCase',
    );
    return _repository.requestTrip(
      clientId: clientId,
      driverId: driverId,
      pickup: pickup,
      destination: destination,
      fareEstimate: fareEstimate,
    );
  }
}
