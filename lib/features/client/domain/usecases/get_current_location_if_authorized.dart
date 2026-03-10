import '../entities/geo_coordinates.dart';
import '../repositories/location_repository.dart';

class GetCurrentLocationIfAuthorized {
  const GetCurrentLocationIfAuthorized(this._locationRepository);

  final LocationRepository _locationRepository;

  Future<GeoCoordinates?> call() {
    return _locationRepository.fetchCurrentLocationIfAuthorized();
  }
}
