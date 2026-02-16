import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/config/environment_config.dart';
import '../../../../core/data/network/google_places_api_client.dart';
import '../../../../core/data/network/providers/http_client_provider.dart';
import '../../domain/repositories/places_repository.dart';
import '../mappers/place_details_mapper.dart';
import '../mappers/place_suggestion_mapper.dart';
import '../repositories/places_repository_impl.dart';

final googlePlacesApiClientProvider = Provider<GooglePlacesApiClient>((ref) {
  return GooglePlacesApiClient(
    ref.watch(httpClientProvider),
    EnvironmentConfig.googleMapsApiKey,
  );
});

final placesRepositoryImplementationProvider = Provider<PlacesRepository>((
  ref,
) {
  return PlacesRepositoryImpl(
    ref.watch(googlePlacesApiClientProvider),
    const PlaceSuggestionMapper(),
    const PlaceDetailsMapper(),
  );
});
