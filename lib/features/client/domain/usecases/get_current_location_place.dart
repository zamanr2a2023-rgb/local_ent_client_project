import '../entities/place_details.dart';
import '../repositories/location_repository.dart';
import '../repositories/places_repository.dart';

class GetCurrentLocationPlace {
  GetCurrentLocationPlace(
    this._locationRepository,
    this._placesRepository,
  );

  final LocationRepository _locationRepository;
  final PlacesRepository _placesRepository;

  Future<PlaceDetails> call() async {
    final coordinates = await _locationRepository.fetchCurrentLocation();
    return _placesRepository.getPlaceDetailsFromCoordinates(
      latitude: coordinates.latitude,
      longitude: coordinates.longitude,
    );
  }
}
