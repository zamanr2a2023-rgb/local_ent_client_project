import 'dart:developer';

import '../repositories/place_name_repository.dart';

class GetPlaceNameUseCase {
  GetPlaceNameUseCase(this._repository);

  final PlaceNameRepository _repository;

  Future<String?> execute({
    required double latitude,
    required double longitude,
    required String locale,
  }) {
    log(
      'Resolving place name for $latitude,$longitude in locale=$locale.',
      name: 'GetPlaceNameUseCase',
    );
    return _repository.resolvePlaceName(
      latitude: latitude,
      longitude: longitude,
      locale: locale,
    );
  }
}
