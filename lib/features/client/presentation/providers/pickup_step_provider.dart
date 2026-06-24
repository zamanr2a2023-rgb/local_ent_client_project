import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/policies/place_autocomplete_policy.dart';
import '../../application/providers/place_autocomplete_policy_provider.dart';
import '../../domain/entities/geo_coordinates.dart';
import '../../domain/entities/place_details.dart';
import '../../domain/entities/place_suggestion.dart';
import '../../domain/entities/place_suggestions_request.dart';
import '../../domain/exceptions/location_permission_exception.dart';
import '../../application/providers/client_domain_providers.dart';
import '../../domain/usecases/get_current_location_if_authorized.dart';
import '../../domain/usecases/get_current_location_place.dart';
import '../../domain/usecases/get_place_details.dart';
import '../../domain/usecases/get_place_details_from_coordinates.dart';
import '../../domain/usecases/get_place_suggestions.dart';
import '../utils/place_autocomplete_session_token_generator.dart';

enum PickupStepFailure {
  locationPermissionDenied,
  currentLocationFailed,
  suggestionsFailed,
  selectionFailed,
  reverseGeocodeFailed,
}

class PickupStepState {
  const PickupStepState({
    required this.query,
    required this.isLoadingSuggestions,
    required this.isLoadingDetails,
    required this.isLoadingCurrentLocation,
    required this.isLoadingReverseGeocode,
    required this.suggestions,
    required this.selectedPlace,
    required this.currentClientLocation,
    required this.failure,
    required this.isPermissionDenied,
    required this.isManualEntry,
  });

  final String query;
  final bool isLoadingSuggestions;
  final bool isLoadingDetails;
  final bool isLoadingCurrentLocation;
  final bool isLoadingReverseGeocode;
  final List<PlaceSuggestion> suggestions;
  final PlaceDetails? selectedPlace;
  final GeoCoordinates? currentClientLocation;
  final PickupStepFailure? failure;
  final bool isPermissionDenied;
  final bool isManualEntry;

  PickupStepState copyWith({
    String? query,
    bool? isLoadingSuggestions,
    bool? isLoadingDetails,
    bool? isLoadingCurrentLocation,
    bool? isLoadingReverseGeocode,
    List<PlaceSuggestion>? suggestions,
    PlaceDetails? selectedPlace,
    GeoCoordinates? currentClientLocation,
    bool clearCurrentClientLocation = false,
    bool clearSelectedPlace = false,
    PickupStepFailure? failure,
    bool? isPermissionDenied,
    bool? isManualEntry,
  }) {
    return PickupStepState(
      query: query ?? this.query,
      isLoadingSuggestions: isLoadingSuggestions ?? this.isLoadingSuggestions,
      isLoadingDetails: isLoadingDetails ?? this.isLoadingDetails,
      isLoadingCurrentLocation:
          isLoadingCurrentLocation ?? this.isLoadingCurrentLocation,
      isLoadingReverseGeocode:
          isLoadingReverseGeocode ?? this.isLoadingReverseGeocode,
      suggestions: suggestions ?? this.suggestions,
      selectedPlace: clearSelectedPlace
          ? null
          : selectedPlace ?? this.selectedPlace,
      currentClientLocation: clearCurrentClientLocation
          ? null
          : currentClientLocation ?? this.currentClientLocation,
      failure: failure,
      isPermissionDenied: isPermissionDenied ?? this.isPermissionDenied,
      isManualEntry: isManualEntry ?? this.isManualEntry,
    );
  }
}

class PickupStepController extends StateNotifier<PickupStepState> {
  PickupStepController(
    this._getSuggestions,
    this._getDetails,
    this._getDetailsFromCoordinates,
    this._getCurrentLocationPlace,
    this._getCurrentLocationIfAuthorized,
    PlaceAutocompletePolicy autocompletePolicy,
  ) : _autocompletePolicy = autocompletePolicy,
      super(
        const PickupStepState(
          query: '',
          isLoadingSuggestions: false,
          isLoadingDetails: false,
          isLoadingCurrentLocation: false,
          isLoadingReverseGeocode: false,
          suggestions: <PlaceSuggestion>[],
          selectedPlace: null,
          currentClientLocation: null,
          failure: null,
          isPermissionDenied: false,
          isManualEntry: false,
        ),
      );

  final GetPlaceSuggestions _getSuggestions;
  final GetPlaceDetails _getDetails;
  final GetPlaceDetailsFromCoordinates _getDetailsFromCoordinates;
  final GetCurrentLocationPlace _getCurrentLocationPlace;
  final GetCurrentLocationIfAuthorized _getCurrentLocationIfAuthorized;
  final PlaceAutocompletePolicy _autocompletePolicy;
  Timer? _suggestionsDebounce;
  int _reverseGeocodeRequestId = 0;
  String? _autocompleteSessionToken;
  GeoCoordinates? _cachedAuthorizedLocationBias;
  bool _didAttemptAuthorizedLocationBias = false;

  Future<void> loadCurrentLocation() async {
    if (state.isManualEntry) {
      return;
    }
    state = state.copyWith(
      isLoadingCurrentLocation: true,
      failure: null,
    );
    developer.log(
      'A iniciar localização atual para recolha.',
      name: 'PickupStepController',
    );
    try {
      final place = await _getCurrentLocationPlace();
      final currentClientLocation = await _resolveCurrentClientLocation(place);
      if (state.isManualEntry) {
        developer.log(
          'Localização atual ignorada por entrada manual ativa.',
          name: 'PickupStepController',
        );
        state = state.copyWith(isLoadingCurrentLocation: false);
        return;
      }
      state = state.copyWith(
        isLoadingCurrentLocation: false,
        selectedPlace: place,
        currentClientLocation: currentClientLocation,
        query: place.formattedAddress,
        isPermissionDenied: false,
      );
      developer.log(
        'Posição real do cliente disponível para o mapa de recolha.',
        name: 'PickupStepController',
      );
    } on LocationPermissionDeniedException catch (error) {
      developer.log(
        'Permissão de localização recusada: ${error.message}.',
        name: 'PickupStepController',
      );
      state = state.copyWith(
        isLoadingCurrentLocation: false,
        isPermissionDenied: true,
        isManualEntry: true,
        failure: PickupStepFailure.locationPermissionDenied,
      );
    } catch (error) {
      developer.log(
        'Erro ao obter localização atual: $error',
        name: 'PickupStepController',
      );
      state = state.copyWith(
        isLoadingCurrentLocation: false,
        failure: PickupStepFailure.currentLocationFailed,
      );
    }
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
      const Duration(milliseconds: 350),
      () => _loadSuggestions(trimmed),
    );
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
      'A procurar sugestões para recolha "$query".',
      name: 'PickupStepController',
    );
    try {
      final biasCoordinates = await _resolveSuggestionBiasCoordinates();
      final biasStatus = _resolveBiasStatus(biasCoordinates);
      developer.log(
        'Autocomplete de recolha com países '
        '${_autocompletePolicy.countryCodes.join(', ')} e bias=$biasStatus.',
        name: 'PickupStepController',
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
          name: 'PickupStepController',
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
        name: 'PickupStepController',
      );
      _clearAutocompleteSessionIfNeeded();
      state = state.copyWith(
        isLoadingSuggestions: false,
        failure: PickupStepFailure.suggestionsFailed,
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
      'A selecionar recolha ${suggestion.description}.',
      name: 'PickupStepController',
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
        isManualEntry: false,
      );
    } catch (error) {
      developer.log(
        'Erro ao obter detalhes: $error',
        name: 'PickupStepController',
      );
      _clearAutocompleteSessionIfNeeded();
      state = state.copyWith(
        isLoadingDetails: false,
        failure: PickupStepFailure.selectionFailed,
      );
    }
  }

  Future<void> updatePlaceFromPin({
    required double latitude,
    required double longitude,
  }) async {
    if (state.isManualEntry || state.selectedPlace == null) {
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
      'A atualizar morada da recolha para ($latitude, $longitude).',
      name: 'PickupStepController',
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
        'Morada da recolha atualizada para ${details.formattedAddress}.',
        name: 'PickupStepController',
      );
    } catch (error) {
      if (requestId != _reverseGeocodeRequestId) {
        return;
      }
      developer.log(
        'Falha na geocodificação reversa da recolha: $error',
        name: 'PickupStepController',
      );
      state = state.copyWith(
        isLoadingReverseGeocode: false,
        failure: PickupStepFailure.reverseGeocodeFailed,
      );
    }
  }

  void enableManualEntry() {
    state = state.copyWith(
      query: '',
      suggestions: <PlaceSuggestion>[],
      failure: null,
      isManualEntry: true,
    );
    developer.log(
      'Entrada manual de recolha ativada.',
      name: 'PickupStepController',
    );
  }

  void disableManualEntry() {
    if (!state.isManualEntry) {
      return;
    }
    _clearAutocompleteSessionIfNeeded();
    state = state.copyWith(
      suggestions: <PlaceSuggestion>[],
      failure: null,
      isManualEntry: false,
    );
    developer.log(
      'Entrada manual de recolha desativada.',
      name: 'PickupStepController',
    );
  }

  void resetSelection() {
    _clearAutocompleteSessionIfNeeded();
    state = state.copyWith(
      clearSelectedPlace: true,
      query: '',
      suggestions: <PlaceSuggestion>[],
      failure: null,
      isManualEntry: false,
    );
    developer.log(
      'Seleção de recolha reiniciada.',
      name: 'PickupStepController',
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
      'Sessão de autocomplete criada para recolha.',
      name: 'PickupStepController',
    );
    return token;
  }

  void _clearAutocompleteSessionIfNeeded() {
    if (_autocompleteSessionToken == null) {
      return;
    }
    developer.log(
      'Sessão de autocomplete limpa para recolha.',
      name: 'PickupStepController',
    );
    _autocompleteSessionToken = null;
  }

  Future<GeoCoordinates?> _resolveSuggestionBiasCoordinates() async {
    if (!_autocompletePolicy.usesLocationBias) {
      developer.log(
        'Bias local suprimido pela política de autocomplete ativa.',
        name: 'PickupStepController',
      );
      return null;
    }
    final selectedPlace = state.selectedPlace;
    if (selectedPlace != null) {
      return GeoCoordinates(
        latitude: selectedPlace.latitude,
        longitude: selectedPlace.longitude,
      );
    }
    if (_didAttemptAuthorizedLocationBias) {
      return _cachedAuthorizedLocationBias;
    }
    _didAttemptAuthorizedLocationBias = true;
    final coordinates = await _getCurrentLocationIfAuthorized();
    _cachedAuthorizedLocationBias = coordinates;
    if (coordinates != null) {
      state = state.copyWith(currentClientLocation: coordinates);
      developer.log(
        'Posição real do cliente atualizada a partir da localização autorizada.',
        name: 'PickupStepController',
      );
    }
    return coordinates;
  }

  Future<GeoCoordinates> _resolveCurrentClientLocation(
    PlaceDetails fallbackPlace,
  ) async {
    final authorizedCoordinates = await _getCurrentLocationIfAuthorized();
    final coordinates =
        authorizedCoordinates ??
        GeoCoordinates(
          latitude: fallbackPlace.latitude,
          longitude: fallbackPlace.longitude,
        );
    _cachedAuthorizedLocationBias = coordinates;
    _didAttemptAuthorizedLocationBias = true;
    return coordinates;
  }

  String _resolveBiasStatus(GeoCoordinates? biasCoordinates) {
    if (!_autocompletePolicy.usesLocationBias) {
      return 'suprimido';
    }
    return biasCoordinates == null ? 'indisponível' : 'ativo';
  }
}

final pickupStepProvider =
    StateNotifierProvider.autoDispose<PickupStepController, PickupStepState>((
      ref,
    ) {
      return PickupStepController(
        ref.watch(getPlaceSuggestionsProvider),
        ref.watch(getPlaceDetailsProvider),
        ref.watch(getPlaceDetailsFromCoordinatesProvider),
        ref.watch(getCurrentLocationPlaceProvider),
        ref.watch(getCurrentLocationIfAuthorizedProvider),
        ref.watch(placeAutocompletePolicyProvider),
      );
    });
