import 'dart:developer';

import '../config/trip_pricing_config.dart';
import '../entities/fare_estimate.dart';
import '../entities/lat_lng.dart';
import '../repositories/trips_repository.dart';

class EstimateFareUseCase {
  EstimateFareUseCase(this._repository);

  final TripsRepository _repository;

  Future<FareEstimate> execute({
    required LatLngEntity pickup,
    required LatLngEntity destination,
    required String driverId,
  }) async {
    log(
      'Estimating fare for driverId=$driverId.',
      name: 'EstimateFareUseCase',
    );
    final baseEstimate = await _repository.estimateFare(
      pickup: pickup,
      destination: destination,
      driverId: driverId,
    );
    final price = TripPricingConfig.baseFare +
        baseEstimate.distanceKm * TripPricingConfig.ratePerKm;
    log(
      'Fare estimated: distance=${baseEstimate.distanceKm}km, '
      'duration=${baseEstimate.durationMinutes}min, '
      'price=$price.',
      name: 'EstimateFareUseCase',
    );
    return FareEstimate(
      distanceKm: baseEstimate.distanceKm,
      durationMinutes: baseEstimate.durationMinutes,
      price: price,
    );
  }
}
