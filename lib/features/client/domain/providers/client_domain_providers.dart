import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../repositories/balance_repository.dart';
import '../repositories/client_repository.dart';
import '../repositories/places_repository.dart';
import '../usecases/get_place_details.dart';
import '../usecases/get_place_suggestions.dart';
import '../usecases/get_client_balance.dart';
import '../usecases/get_client_status.dart';

final clientRepositoryProvider = Provider<ClientRepository>((ref) {
  throw UnimplementedError('ClientRepository deve ser fornecido.');
});

final balanceRepositoryProvider = Provider<BalanceRepository>((ref) {
  throw UnimplementedError('BalanceRepository deve ser fornecido.');
});

final placesRepositoryProvider = Provider<PlacesRepository>((ref) {
  throw UnimplementedError('PlacesRepository deve ser fornecido.');
});

final getClientStatusProvider = Provider<GetClientStatus>((ref) {
  return GetClientStatus(ref.watch(clientRepositoryProvider));
});

final getClientBalanceProvider = Provider<GetClientBalance>((ref) {
  return GetClientBalance(ref.watch(balanceRepositoryProvider));
});

final getPlaceSuggestionsProvider = Provider<GetPlaceSuggestions>((ref) {
  return GetPlaceSuggestions(ref.watch(placesRepositoryProvider));
});

final getPlaceDetailsProvider = Provider<GetPlaceDetails>((ref) {
  return GetPlaceDetails(ref.watch(placesRepositoryProvider));
});
