import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/place_details.dart';
import '../../domain/entities/place_suggestion.dart';
import '../../domain/exceptions/location_permission_exception.dart';
import '../../application/providers/client_domain_providers.dart';
import '../../domain/usecases/get_current_location_place.dart';
import '../../domain/usecases/get_place_details.dart';
import '../../domain/usecases/get_place_details_from_coordinates.dart';
import '../../domain/usecases/get_place_suggestions.dart';

class PickupStepState {
  const PickupStepState({
    required this.query,
    required this.isLoadingSuggestions,
    required this.isLoadingDetails,
    required this.isLoadingCurrentLocation,
    required this.isLoadingReverseGeocode,
    required this.suggestions,
    required this.selectedPlace,
    required this.errorMessage,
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
  final String? errorMessage;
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
    bool clearSelectedPlace = false,
    String? errorMessage,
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
      errorMessage: errorMessage,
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
  ) : super(
        const PickupStepState(
          query: '',
          isLoadingSuggestions: false,
          isLoadingDetails: false,
          isLoadingCurrentLocation: false,
          isLoadingReverseGeocode: false,
          suggestions: <PlaceSuggestion>[],
          selectedPlace: null,
          errorMessage: null,
          isPermissionDenied: false,
          isManualEntry: false,
        ),
      );

  final GetPlaceSuggestions _getSuggestions;
  final GetPlaceDetails _getDetails;
  final GetPlaceDetailsFromCoordinates _getDetailsFromCoordinates;
  final GetCurrentLocationPlace _getCurrentLocationPlace;
  Timer? _suggestionsDebounce;
  int _reverseGeocodeRequestId = 0;

  Future<void> loadCurrentLocation() async {
    if (state.isManualEntry) {
      return;
    }
    state = state.copyWith(
      isLoadingCurrentLocation: true,
      errorMessage: null,
    );
    developer.log(
      'A iniciar localização atual para recolha.',
      name: 'PickupStepController',
    );
    try {
      final place = await _getCurrentLocationPlace();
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
        query: place.formattedAddress,
        isPermissionDenied: false,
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
        errorMessage:
            'Precisamos da localização para sugerir a recolha. '
            'Escreve a morada manualmente.',
      );
    } catch (error) {
      developer.log(
        'Erro ao obter localização atual: $error',
        name: 'PickupStepController',
      );
      state = state.copyWith(
        isLoadingCurrentLocation: false,
        errorMessage: 'Não foi possível obter a localização atual.',
      );
    }
  }

  Future<void> updateQuery(String query) async {
    state = state.copyWith(
      query: query,
      errorMessage: null,
    );
    final trimmed = query.trim();
    _suggestionsDebounce?.cancel();
    if (trimmed.length < 3) {
      state = state.copyWith(
        suggestions: <PlaceSuggestion>[],
        isLoadingSuggestions: false,
      );
      return;
    }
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
    developer.log(
      'A procurar sugestões para recolha "$query".',
      name: 'PickupStepController',
    );
    try {
      final results = await _getSuggestions(query);
      if (state.query.trim() != query) {
        developer.log(
          'Sugestões ignoradas para "$query" (pesquisa atual mudou).',
          name: 'PickupStepController',
        );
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
      state = state.copyWith(
        isLoadingSuggestions: false,
        errorMessage: 'Não foi possível obter sugestões de recolha.',
      );
    }
  }

  Future<void> selectSuggestion(PlaceSuggestion suggestion) async {
    state = state.copyWith(
      isLoadingDetails: true,
      errorMessage: null,
      suggestions: <PlaceSuggestion>[],
    );
    developer.log(
      'A selecionar recolha ${suggestion.description}.',
      name: 'PickupStepController',
    );
    try {
      final details = await _getDetails(suggestion.placeId);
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
      state = state.copyWith(
        isLoadingDetails: false,
        errorMessage: 'Não foi possível obter a recolha selecionada.',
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
      errorMessage: null,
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
        errorMessage: 'Não foi possível atualizar a recolha no mapa.',
      );
    }
  }

  void enableManualEntry() {
    state = state.copyWith(
      clearSelectedPlace: true,
      suggestions: <PlaceSuggestion>[],
      errorMessage: null,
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
    state = state.copyWith(
      suggestions: <PlaceSuggestion>[],
      errorMessage: null,
      isManualEntry: false,
    );
    developer.log(
      'Entrada manual de recolha desativada.',
      name: 'PickupStepController',
    );
  }

  void resetSelection() {
    state = state.copyWith(
      clearSelectedPlace: true,
      suggestions: <PlaceSuggestion>[],
      errorMessage: null,
      isManualEntry: false,
    );
    developer.log(
      'Seleção de recolha reiniciada.',
      name: 'PickupStepController',
    );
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
      );
    });
