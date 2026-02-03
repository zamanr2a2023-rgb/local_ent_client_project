import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../repositories/balance_repository.dart';
import '../repositories/client_repository.dart';
import '../repositories/location_repository.dart';
import '../repositories/places_repository.dart';
import '../repositories/transport_type_repository.dart';
import '../usecases/get_current_location_place.dart';
import '../usecases/get_default_transport_type.dart';
import '../usecases/get_place_details.dart';
import '../usecases/get_place_details_from_coordinates.dart';
import '../usecases/get_place_suggestions.dart';
import '../usecases/get_client_balance.dart';
import '../usecases/watch_client_balance.dart';
import '../usecases/get_client_status.dart';
import '../usecases/get_transport_types.dart';
import '../usecases/compute_balance_impact.dart';
import '../usecases/validate_trip_eligibility.dart';
import '../usecases/build_trip_request.dart';
import '../../../pricing/domain/providers/pricing_domain_providers.dart';

final clientRepositoryProvider = Provider<ClientRepository>((ref) {
  throw UnimplementedError('ClientRepository deve ser fornecido.');
});

final balanceRepositoryProvider = Provider<BalanceRepository>((ref) {
  throw UnimplementedError('BalanceRepository deve ser fornecido.');
});

final placesRepositoryProvider = Provider<PlacesRepository>((ref) {
  throw UnimplementedError('PlacesRepository deve ser fornecido.');
});

final locationRepositoryProvider = Provider<LocationRepository>((ref) {
  throw UnimplementedError('LocationRepository deve ser fornecido.');
});

final transportTypeRepositoryProvider =
    Provider<TransportTypeRepository>((ref) {
  throw UnimplementedError('TransportTypeRepository deve ser fornecido.');
});

final getClientStatusProvider = Provider<GetClientStatus>((ref) {
  return GetClientStatus(ref.watch(clientRepositoryProvider));
});

final getClientBalanceProvider = Provider<GetClientBalance>((ref) {
  return GetClientBalance(ref.watch(balanceRepositoryProvider));
});

final validateTripEligibilityProvider = Provider<ValidateTripEligibility>((
  ref,
) {
  return ValidateTripEligibility(ref.watch(getClientBalanceProvider));
});

final computeBalanceImpactProvider = Provider<ComputeBalanceImpact>((ref) {
  return const ComputeBalanceImpact();
});

final watchClientBalanceProvider = Provider<WatchClientBalance>((ref) {
  return WatchClientBalance(ref.watch(balanceRepositoryProvider));
});

final getPlaceSuggestionsProvider = Provider<GetPlaceSuggestions>((ref) {
  return GetPlaceSuggestions(ref.watch(placesRepositoryProvider));
});

final getPlaceDetailsProvider = Provider<GetPlaceDetails>((ref) {
  return GetPlaceDetails(ref.watch(placesRepositoryProvider));
});

final getPlaceDetailsFromCoordinatesProvider =
    Provider<GetPlaceDetailsFromCoordinates>((ref) {
  return GetPlaceDetailsFromCoordinates(ref.watch(placesRepositoryProvider));
});

final getCurrentLocationPlaceProvider =
    Provider<GetCurrentLocationPlace>((ref) {
  return GetCurrentLocationPlace(
    ref.watch(locationRepositoryProvider),
    ref.watch(placesRepositoryProvider),
  );
});

final getTransportTypesProvider = Provider<GetTransportTypes>((ref) {
  return GetTransportTypes(ref.watch(transportTypeRepositoryProvider));
});

final getDefaultTransportTypeProvider =
    Provider<GetDefaultTransportType>((ref) {
  return GetDefaultTransportType(ref.watch(transportTypeRepositoryProvider));
});

final buildTripRequestProvider = Provider<BuildTripRequest>((ref) {
  return BuildTripRequest(ref.watch(resolveTariffMultiplierProvider));
});
