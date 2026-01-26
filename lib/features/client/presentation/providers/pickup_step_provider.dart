import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/place_details.dart';
import '../../domain/entities/place_suggestion.dart';
import '../../domain/exceptions/location_permission_exception.dart';
import '../../domain/providers/client_domain_providers.dart';
import '../../domain/usecases/get_current_location_place.dart';
import '../../domain/usecases/get_place_details.dart';
import '../../domain/usecases/get_place_suggestions.dart';

class PickupStepState {
  const PickupStepState({
    required this.query,
    required this.isLoadingSuggestions,
    required this.isLoadingDetails,
    required this.isLoadingCurrentLocation,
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
    List<PlaceSuggestion>? suggestions,
    PlaceDetails? selectedPlace,
    bool clearSelectedPlace = false,
    String? errorMessage,
    bool? isPermissionDenied,
    bool? isManualEntry,
  }) {
    return PickupStepState(
      query: query ?? this.query,
      isLoadingSuggestions:
          isLoadingSuggestions ?? this.isLoadingSuggestions,
      isLoadingDetails: isLoadingDetails ?? this.isLoadingDetails,
      isLoadingCurrentLocation:
          isLoadingCurrentLocation ?? this.isLoadingCurrentLocation,
      suggestions: suggestions ?? this.suggestions,
      selectedPlace:
          clearSelectedPlace ? null : selectedPlace ?? this.selectedPlace,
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
    this._getCurrentLocationPlace,
  ) : super(
          const PickupStepState(
            query: '',
            isLoadingSuggestions: false,
            isLoadingDetails: false,
            isLoadingCurrentLocation: false,
            suggestions: <PlaceSuggestion>[],
            selectedPlace: null,
            errorMessage: null,
            isPermissionDenied: false,
            isManualEntry: false,
          ),
        );

  final GetPlaceSuggestions _getSuggestions;
  final GetPlaceDetails _getDetails;
  final GetCurrentLocationPlace _getCurrentLocationPlace;
  Timer? _suggestionsDebounce;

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
        errorMessage:
            'Não foi possível obter a localização atual.',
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

final pickupStepProvider = StateNotifierProvider.autoDispose<
    PickupStepController, PickupStepState>((ref) {
  return PickupStepController(
    ref.watch(getPlaceSuggestionsProvider),
    ref.watch(getPlaceDetailsProvider),
    ref.watch(getCurrentLocationPlaceProvider),
  );
});
