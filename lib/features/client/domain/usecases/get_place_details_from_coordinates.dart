import '../entities/place_details.dart';
import '../repositories/places_repository.dart';

class GetPlaceDetailsFromCoordinates {
  const GetPlaceDetailsFromCoordinates(this._repository);

  final PlacesRepository _repository;

  Future<PlaceDetails> call({
    required double latitude,
    required double longitude,
  }) {
    return _repository.getPlaceDetailsFromCoordinates(
      latitude: latitude,
      longitude: longitude,
    );
  }
}
