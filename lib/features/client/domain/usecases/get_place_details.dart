import '../entities/place_details.dart';
import '../repositories/places_repository.dart';

class GetPlaceDetails {
  const GetPlaceDetails(this._repository);

  final PlacesRepository _repository;

  Future<PlaceDetails> call(String placeId) {
    return _repository.getPlaceDetails(placeId);
  }
}
