import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/policies/place_autocomplete_policy.dart';
import '../../application/providers/place_autocomplete_policy_provider.dart';
import '../../../auth/application/providers/auth_domain_providers.dart';
import '../../../auth/domain/usecases/get_current_user_id.dart';
import '../../../trips/application/providers/trips_domain_providers.dart';
import '../../../trips/domain/usecases/get_recent_client_completed_destinations.dart';
import '../../../../core/services/preferences/destination_preference_entry.dart';
import '../../../../core/services/preferences/recent_destinations_preferences_service.dart';
import '../../../../core/services/providers/recent_destinations_preferences_service_provider.dart';
import '../../domain/entities/geo_coordinates.dart';
import '../../domain/entities/place_details.dart';
import '../../domain/entities/place_suggestion.dart';
import '../../domain/entities/place_suggestions_request.dart';
import '../../application/providers/client_domain_providers.dart';
import '../../domain/usecases/get_current_location_if_authorized.dart';
import '../../domain/usecases/get_place_details.dart';
import '../../domain/usecases/get_place_details_from_coordinates.dart';
import '../../domain/usecases/get_place_suggestions.dart';
import '../utils/place_autocomplete_session_token_generator.dart';

enum DestinationStepFailure {
  suggestionsFailed,
  selectionFailed,
  reverseGeocodeFailed,
}

class DestinationStepState {
  const DestinationStepState({
    required this.query,
    required this.isLoadingSuggestions,
    required this.isLoadingDetails,
    required this.isLoadingReverseGeocode,
    required this.isLoadingRecentDestinations,
    required this.suggestions,
    required this.recentDestinations,
    required this.removableRecentDestinationKeys,
    required this.favoriteDestinations,
    required this.selectedPlace,
    required this.failure,
  });

  final String query;
  final bool isLoadingSuggestions;
  final bool isLoadingDetails;
  final bool isLoadingReverseGeocode;
  final bool isLoadingRecentDestinations;
  final List<PlaceSuggestion> suggestions;
  final List<PlaceDetails> recentDestinations;
  final Set<String> removableRecentDestinationKeys;
  final List<PlaceDetails> favoriteDestinations;
  final PlaceDetails? selectedPlace;
  final DestinationStepFailure? failure;

  bool get shouldShowRecentDestinations => query.trim().isEmpty;
  Set<String> get favoriteDestinationKeys {
    return favoriteDestinations.map(_destinationKey).toSet();
  }

  DestinationStepState copyWith({
    String? query,
    bool? isLoadingSuggestions,
    bool? isLoadingDetails,
    bool? isLoadingReverseGeocode,
    bool? isLoadingRecentDestinations,
    List<PlaceSuggestion>? suggestions,
    List<PlaceDetails>? recentDestinations,
    Set<String>? removableRecentDestinationKeys,
    List<PlaceDetails>? favoriteDestinations,
    PlaceDetails? selectedPlace,
    bool clearSelectedPlace = false,
    DestinationStepFailure? failure,
  }) {
    return DestinationStepState(
      query: query ?? this.query,
      isLoadingSuggestions: isLoadingSuggestions ?? this.isLoadingSuggestions,
      isLoadingDetails: isLoadingDetails ?? this.isLoadingDetails,
      isLoadingReverseGeocode:
          isLoadingReverseGeocode ?? this.isLoadingReverseGeocode,
      isLoadingRecentDestinations:
          isLoadingRecentDestinations ?? this.isLoadingRecentDestinations,
      suggestions: suggestions ?? this.suggestions,
      recentDestinations: recentDestinations ?? this.recentDestinations,
      removableRecentDestinationKeys:
          removableRecentDestinationKeys ?? this.removableRecentDestinationKeys,
      favoriteDestinations: favoriteDestinations ?? this.favoriteDestinations,
      selectedPlace: clearSelectedPlace
          ? null
          : selectedPlace ?? this.selectedPlace,
      failure: failure,
    );
  }
}

class DestinationStepController extends StateNotifier<DestinationStepState> {
  DestinationStepController(
    this._getSuggestions,
    this._getDetails,
    this._getDetailsFromCoordinates,
    this._getCurrentLocationIfAuthorized,
    this._getCurrentUserId,
    this._getRecentDestinations,
    this._recentDestinationsPreferencesService,
    PlaceAutocompletePolicy autocompletePolicy,
  ) : _autocompletePolicy = autocompletePolicy,
      super(
        const DestinationStepState(
          query: '',
          isLoadingSuggestions: false,
          isLoadingDetails: false,
          isLoadingReverseGeocode: false,
          isLoadingRecentDestinations: false,
          suggestions: <PlaceSuggestion>[],
          recentDestinations: <PlaceDetails>[],
          removableRecentDestinationKeys: <String>{},
          favoriteDestinations: <PlaceDetails>[],
          selectedPlace: null,
          failure: null,
        ),
      );

  final GetPlaceSuggestions _getSuggestions;
  final GetPlaceDetails _getDetails;
  final GetPlaceDetailsFromCoordinates _getDetailsFromCoordinates;
  final GetCurrentLocationIfAuthorized _getCurrentLocationIfAuthorized;
  final GetCurrentUserId _getCurrentUserId;
  final GetRecentClientCompletedDestinations _getRecentDestinations;
  final RecentDestinationsPreferencesService
  _recentDestinationsPreferencesService;
  final PlaceAutocompletePolicy _autocompletePolicy;
  Timer? _suggestionsDebounce;
  int _reverseGeocodeRequestId = 0;
  String? _autocompleteSessionToken;
  GeoCoordinates? _cachedAuthorizedLocationBias;
  bool _didAttemptAuthorizedLocationBias = false;

  Future<void> loadRecentDestinations() async {
    final clientId = _getCurrentUserId();
    if (clientId == null || clientId.isEmpty) {
      developer.log(
        'Cliente autenticado indisponível para destinos recentes.',
        name: 'DestinationStepController',
      );
      state = state.copyWith(
        recentDestinations: const <PlaceDetails>[],
        removableRecentDestinationKeys: const <String>{},
        favoriteDestinations: const <PlaceDetails>[],
        isLoadingRecentDestinations: false,
      );
      return;
    }
    developer.log(
      'A iniciar carregamento de destinos recentes para $clientId.',
      name: 'DestinationStepController',
    );
    state = state.copyWith(
      isLoadingRecentDestinations: true,
      failure: null,
    );
    try {
      final hiddenKeys = await _recentDestinationsPreferencesService
          .readHiddenKeys(clientId);
      final favoriteDestinations = await _recentDestinationsPreferencesService
          .readFavoriteDestinations(clientId);
      final selectedDestinations = await _recentDestinationsPreferencesService
          .readSelectedDestinations(clientId);
      final failedDestination = await _recentDestinationsPreferencesService
          .readFailedDestination(clientId);
      final recentDestinations = await _getRecentDestinations(
        clientId: clientId,
      );
      final mapped = recentDestinations
          .map(
            (destination) => PlaceDetails(
              latitude: destination.latitude,
              longitude: destination.longitude,
              formattedAddress: destination.address,
            ),
          )
          .where(
            (destination) => !hiddenKeys.contains(_destinationKey(destination)),
          )
          .toList(growable: false);
      final removableRecentDestinationKeys = mapped
          .map(_destinationKey)
          .followedBy(
            selectedDestinations.map((destination) {
              return _destinationKey(_placeFromEntry(destination));
            }),
          )
          .toSet();
      final mergedDestinations = _mergeLocalDestinations(
        favoriteDestinations: favoriteDestinations
            .map(_placeFromEntry)
            .toList(
              growable: false,
            ),
        selectedDestinations: selectedDestinations
            .map(_placeFromEntry)
            .where(
              (destination) =>
                  !hiddenKeys.contains(_destinationKey(destination)),
            )
            .toList(growable: false),
        failedDestination: failedDestination == null
            ? null
            : _placeFromEntry(failedDestination),
        recentDestinations: mapped,
      );
      state = state.copyWith(
        isLoadingRecentDestinations: false,
        recentDestinations: mergedDestinations,
        removableRecentDestinationKeys: removableRecentDestinationKeys,
        favoriteDestinations: favoriteDestinations
            .map(_placeFromEntry)
            .toList(growable: false),
      );
      developer.log(
        'Carregamento de destinos locais concluído: '
        'favoritos=${favoriteDestinations.length}, '
        'confirmados=${selectedDestinations.length}, '
        'falhado=${failedDestination == null ? 0 : 1}, '
        'recentes=${mapped.length}, visíveis=${mergedDestinations.length}.',
        name: 'DestinationStepController',
      );
    } catch (error, stackTrace) {
      developer.log(
        'Erro ao carregar destinos recentes: $error',
        name: 'DestinationStepController',
        stackTrace: stackTrace,
      );
      state = state.copyWith(
        isLoadingRecentDestinations: false,
        recentDestinations: const <PlaceDetails>[],
        removableRecentDestinationKeys: const <String>{},
        favoriteDestinations: const <PlaceDetails>[],
      );
    }
  }

  Future<void> removeRecentDestination(PlaceDetails destination) async {
    final clientId = _getCurrentUserId();
    if (clientId == null || clientId.isEmpty) {
      developer.log(
        'Cliente autenticado indisponível para ocultar destino recente.',
        name: 'DestinationStepController',
      );
      return;
    }
    final destinationKey = _destinationKey(destination);
    await _recentDestinationsPreferencesService.hideDestination(
      clientId: clientId,
      destinationKey: destinationKey,
    );
    final updatedDestinations = state.recentDestinations
        .where((item) => _destinationKey(item) != destinationKey)
        .toList(growable: false);
    final updatedRemovableKeys = Set<String>.from(
      state.removableRecentDestinationKeys,
    )..remove(destinationKey);
    state = state.copyWith(
      recentDestinations: updatedDestinations,
      removableRecentDestinationKeys: updatedRemovableKeys,
    );
    developer.log(
      'Destino recente removido da lista: ${destination.formattedAddress}.',
      name: 'DestinationStepController',
    );
  }

  Future<void> saveConfirmedDestination(PlaceDetails destination) async {
    final clientId = _getCurrentUserId();
    if (clientId == null || clientId.isEmpty) {
      developer.log(
        'Cliente autenticado indisponível para guardar destino confirmado.',
        name: 'DestinationStepController',
      );
      return;
    }
    await _recentDestinationsPreferencesService.saveSelectedDestination(
      clientId: clientId,
      destination: _entryFromPlace(destination),
    );
    developer.log(
      'Destino confirmado guardado no histórico local: '
      '${destination.formattedAddress}.',
      name: 'DestinationStepController',
      level: 1000,
    );
  }

  Future<void> toggleFavoriteDestination(PlaceDetails destination) async {
    final clientId = _getCurrentUserId();
    if (clientId == null || clientId.isEmpty) {
      developer.log(
        'Cliente autenticado indisponível para atualizar favorito.',
        name: 'DestinationStepController',
      );
      return;
    }
    final key = _destinationKey(destination);
    final isFavorite = state.favoriteDestinationKeys.contains(key);
    if (isFavorite) {
      await _recentDestinationsPreferencesService.removeFavoriteDestination(
        clientId: clientId,
        destinationKey: key,
      );
    } else {
      await _recentDestinationsPreferencesService.saveFavoriteDestination(
        clientId: clientId,
        destination: _entryFromPlace(destination),
      );
    }
    await loadRecentDestinations();
    developer.log(
      'Favorito de destino atualizado para $clientId ($key).',
      name: 'DestinationStepController',
      level: 1000,
    );
  }

  Future<void> updateQuery(String query) async {
    state = state.copyWith(
      query: query,
      failure: null,
    );
    final trimmed = query.trim();
    _suggestionsDebounce?.cancel();
    if (trimmed.isEmpty) {
      _clearAutocompleteSessionIfNeeded();
      state = state.copyWith(
        suggestions: <PlaceSuggestion>[],
        isLoadingSuggestions: false,
      );
      return;
    }
    state = state.copyWith(isLoadingSuggestions: true);
    _suggestionsDebounce = Timer(
      const Duration(milliseconds: 250),
      () => _loadSuggestions(trimmed),
    );
  }

  Future<void> warmupLocationBias() async {
    await _resolveAuthorizedLocationBias();
  }

  @override
  void dispose() {
    _suggestionsDebounce?.cancel();
    super.dispose();
  }

  Future<void> _loadSuggestions(String query) async {
    state = state.copyWith(isLoadingSuggestions: true);
    final sessionToken = _ensureAutocompleteSession();
    developer.log(
      'A procurar sugestões para "$query".',
      name: 'DestinationStepController',
    );
    try {
      final biasCoordinates = await _resolveAuthorizedLocationBias();
      final biasStatus = _resolveBiasStatus(biasCoordinates);
      developer.log(
        'Autocomplete de destino com países '
        '${_autocompletePolicy.countryCodes.join(', ')} e bias=$biasStatus.',
        name: 'DestinationStepController',
      );
      final results = await _getSuggestions(
        PlaceSuggestionsRequest(
          query: query,
          countryCodes: _autocompletePolicy.countryCodes,
          sessionToken: sessionToken,
          locationBias: biasCoordinates,
        ),
      );
      if (state.query.trim() != query) {
        developer.log(
          'Sugestões ignoradas para "$query" (pesquisa atual mudou).',
          name: 'DestinationStepController',
        );
        state = state.copyWith(isLoadingSuggestions: false);
        return;
      }
      state = state.copyWith(
        isLoadingSuggestions: false,
        suggestions: results,
      );
    } catch (error) {
      developer.log(
        'Erro ao obter sugestões: $error',
        name: 'DestinationStepController',
      );
      _clearAutocompleteSessionIfNeeded();
      state = state.copyWith(
        isLoadingSuggestions: false,
        failure: DestinationStepFailure.suggestionsFailed,
      );
    }
  }

  Future<void> selectSuggestion(PlaceSuggestion suggestion) async {
    state = state.copyWith(
      isLoadingDetails: true,
      failure: null,
      suggestions: <PlaceSuggestion>[],
    );
    developer.log(
      'A selecionar destino ${suggestion.description}.',
      name: 'DestinationStepController',
    );
    try {
      final details = await _getDetails(
        suggestion.placeId,
        sessionToken: _autocompleteSessionToken,
      );
      _clearAutocompleteSessionIfNeeded();
      state = state.copyWith(
        isLoadingDetails: false,
        selectedPlace: details,
        query: suggestion.description,
      );
    } catch (error) {
      developer.log(
        'Erro ao obter detalhes: $error',
        name: 'DestinationStepController',
      );
      _clearAutocompleteSessionIfNeeded();
      state = state.copyWith(
        isLoadingDetails: false,
        failure: DestinationStepFailure.selectionFailed,
      );
    }
  }

  Future<void> updatePlaceFromPin({
    required double latitude,
    required double longitude,
  }) async {
    if (state.selectedPlace == null) {
      return;
    }
    final current = state.selectedPlace!;
    if ((current.latitude - latitude).abs() < 0.00005 &&
        (current.longitude - longitude).abs() < 0.00005) {
      return;
    }
    final requestId = ++_reverseGeocodeRequestId;
    state = state.copyWith(
      isLoadingReverseGeocode: true,
      failure: null,
    );
    developer.log(
      'A atualizar morada do destino para ($latitude, $longitude).',
      name: 'DestinationStepController',
    );
    try {
      final details = await _getDetailsFromCoordinates(
        latitude: latitude,
        longitude: longitude,
      );
      if (requestId != _reverseGeocodeRequestId) {
        return;
      }
      state = state.copyWith(
        isLoadingReverseGeocode: false,
        selectedPlace: details,
        query: details.formattedAddress,
      );
      developer.log(
        'Morada do destino atualizada para ${details.formattedAddress}.',
        name: 'DestinationStepController',
      );
    } catch (error) {
      if (requestId != _reverseGeocodeRequestId) {
        return;
      }
      developer.log(
        'Falha na geocodificação reversa do destino: $error',
        name: 'DestinationStepController',
      );
      state = state.copyWith(
        isLoadingReverseGeocode: false,
        failure: DestinationStepFailure.reverseGeocodeFailed,
      );
    }
  }

  void selectRecentDestination(PlaceDetails destination) {
    _clearAutocompleteSessionIfNeeded();
    state = state.copyWith(
      selectedPlace: destination,
      query: destination.formattedAddress,
      suggestions: <PlaceSuggestion>[],
      failure: null,
    );
    developer.log(
      'Destino recente selecionado: ${destination.formattedAddress}.',
      name: 'DestinationStepController',
    );
  }

  void resetSelection() {
    _clearAutocompleteSessionIfNeeded();
    state = state.copyWith(
      clearSelectedPlace: true,
      query: '',
      suggestions: <PlaceSuggestion>[],
      failure: null,
    );
    developer.log(
      'Seleção de destino reiniciada.',
      name: 'DestinationStepController',
    );
  }

  String _ensureAutocompleteSession() {
    final existing = _autocompleteSessionToken;
    if (existing != null && existing.isNotEmpty) {
      return existing;
    }
    final token = PlaceAutocompleteSessionTokenGenerator.generate();
    _autocompleteSessionToken = token;
    developer.log(
      'Sessão de autocomplete criada para destino.',
      name: 'DestinationStepController',
    );
    return token;
  }

  void _clearAutocompleteSessionIfNeeded() {
    if (_autocompleteSessionToken == null) {
      return;
    }
    developer.log(
      'Sessão de autocomplete limpa para destino.',
      name: 'DestinationStepController',
    );
    _autocompleteSessionToken = null;
  }

  Future<GeoCoordinates?> _resolveAuthorizedLocationBias() async {
    if (!_autocompletePolicy.usesLocationBias) {
      developer.log(
        'Bias local suprimido pela política de autocomplete ativa.',
        name: 'DestinationStepController',
      );
      return null;
    }
    if (_didAttemptAuthorizedLocationBias) {
      return _cachedAuthorizedLocationBias;
    }
    _didAttemptAuthorizedLocationBias = true;
    final coordinates = await _getCurrentLocationIfAuthorized();
    _cachedAuthorizedLocationBias = coordinates;
    return coordinates;
  }

  String _resolveBiasStatus(GeoCoordinates? biasCoordinates) {
    if (!_autocompletePolicy.usesLocationBias) {
      return 'suprimido';
    }
    return biasCoordinates == null ? 'indisponível' : 'ativo';
  }

  String _destinationKey(PlaceDetails destination) {
    return _recentDestinationsPreferencesService.destinationKey(
      _entryFromPlace(destination),
    );
  }

  List<PlaceDetails> _mergeLocalDestinations({
    required List<PlaceDetails> favoriteDestinations,
    required List<PlaceDetails> selectedDestinations,
    required PlaceDetails? failedDestination,
    required List<PlaceDetails> recentDestinations,
  }) {
    final merged = <PlaceDetails>[];
    final keys = <String>{};
    void add(PlaceDetails destination) {
      final key = _destinationKey(destination);
      if (key.trim().isEmpty || !keys.add(key)) {
        return;
      }
      merged.add(destination);
    }

    for (final destination in favoriteDestinations) {
      add(destination);
    }
    for (final destination in selectedDestinations) {
      add(destination);
    }
    if (failedDestination != null) {
      add(failedDestination);
    }
    for (final destination in recentDestinations) {
      add(destination);
    }
    return merged;
  }

  DestinationPreferenceEntry _entryFromPlace(PlaceDetails destination) {
    return DestinationPreferenceEntry(
      latitude: destination.latitude,
      longitude: destination.longitude,
      formattedAddress: destination.formattedAddress,
    );
  }

  PlaceDetails _placeFromEntry(DestinationPreferenceEntry entry) {
    return PlaceDetails(
      latitude: entry.latitude,
      longitude: entry.longitude,
      formattedAddress: entry.formattedAddress,
    );
  }
}

String _destinationKey(PlaceDetails destination) {
  return '${destination.latitude.toStringAsFixed(5)}|'
      '${destination.longitude.toStringAsFixed(5)}|'
      '${destination.formattedAddress.trim().toLowerCase().replaceAll(
        RegExp(r'\s+'),
        ' ',
      )}';
}

final destinationStepProvider =
    StateNotifierProvider.autoDispose<
      DestinationStepController,
      DestinationStepState
    >((ref) {
      return DestinationStepController(
        ref.watch(getPlaceSuggestionsProvider),
        ref.watch(getPlaceDetailsProvider),
        ref.watch(getPlaceDetailsFromCoordinatesProvider),
        ref.watch(getCurrentLocationIfAuthorizedProvider),
        ref.watch(getCurrentUserIdProvider),
        ref.watch(getRecentClientCompletedDestinationsProvider),
        ref.watch(recentDestinationsPreferencesServiceProvider),
        ref.watch(placeAutocompletePolicyProvider),
      )..loadRecentDestinations();
    });
