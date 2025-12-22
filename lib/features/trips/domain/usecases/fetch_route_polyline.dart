import 'dart:developer';

import '../entities/lat_lng.dart';
import '../repositories/trips_repository.dart';

class FetchRoutePolylineUseCase {
  FetchRoutePolylineUseCase(this._repository);

  final TripsRepository _repository;

  Future<List<LatLngEntity>> execute({
    required LatLngEntity pickup,
    required LatLngEntity destination,
  }) {
    log(
      'Fetching route polyline for pickup=${pickup.latitude},${pickup.longitude} '
      'destination=${destination.latitude},${destination.longitude}.',
      name: 'FetchRoutePolylineUseCase',
    );
    return _repository.fetchRoutePolyline(
      pickup: pickup,
      destination: destination,
    );
  }
}
