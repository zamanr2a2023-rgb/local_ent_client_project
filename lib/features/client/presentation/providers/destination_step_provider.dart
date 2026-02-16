import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/place_details.dart';
import '../../domain/entities/place_suggestion.dart';
import '../../application/providers/client_domain_providers.dart';
import '../../domain/usecases/get_place_details.dart';
import '../../domain/usecases/get_place_details_from_coordinates.dart';
import '../../domain/usecases/get_place_suggestions.dart';

class DestinationStepState {
  const DestinationStepState({
    required this.query,
    required this.isLoadingSuggestions,
    required this.isLoadingDetails,
    required this.isLoadingReverseGeocode,
    required this.suggestions,
    required this.selectedPlace,
    required this.errorMessage,
  });

  final String query;
  final bool isLoadingSuggestions;
  final bool isLoadingDetails;
  final bool isLoadingReverseGeocode;
  final List<PlaceSuggestion> suggestions;
  final PlaceDetails? selectedPlace;
  final String? errorMessage;

  DestinationStepState copyWith({
    String? query,
    bool? isLoadingSuggestions,
    bool? isLoadingDetails,
    bool? isLoadingReverseGeocode,
    List<PlaceSuggestion>? suggestions,
    PlaceDetails? selectedPlace,
    bool clearSelectedPlace = false,
    String? errorMessage,
  }) {
    return DestinationStepState(
      query: query ?? this.query,
      isLoadingSuggestions: isLoadingSuggestions ?? this.isLoadingSuggestions,
      isLoadingDetails: isLoadingDetails ?? this.isLoadingDetails,
      isLoadingReverseGeocode:
          isLoadingReverseGeocode ?? this.isLoadingReverseGeocode,
      suggestions: suggestions ?? this.suggestions,
      selectedPlace: clearSelectedPlace
          ? null
          : selectedPlace ?? this.selectedPlace,
      errorMessage: errorMessage,
    );
  }
}

class DestinationStepController extends StateNotifier<DestinationStepState> {
  DestinationStepController(
    this._getSuggestions,
    this._getDetails,
    this._getDetailsFromCoordinates,
  ) : super(
        const DestinationStepState(
          query: '',
          isLoadingSuggestions: false,
          isLoadingDetails: false,
          isLoadingReverseGeocode: false,
          suggestions: <PlaceSuggestion>[],
          selectedPlace: null,
          errorMessage: null,
        ),
      );

  final GetPlaceSuggestions _getSuggestions;
  final GetPlaceDetails _getDetails;
  final GetPlaceDetailsFromCoordinates _getDetailsFromCoordinates;
  Timer? _suggestionsDebounce;
  int _reverseGeocodeRequestId = 0;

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
      'A procurar sugestões para "$query".',
      name: 'DestinationStepController',
    );
    try {
      final results = await _getSuggestions(query);
      if (state.query.trim() != query) {
        developer.log(
          'Sugestões ignoradas para "$query" (pesquisa atual mudou).',
          name: 'DestinationStepController',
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
        name: 'DestinationStepController',
      );
      state = state.copyWith(
        isLoadingSuggestions: false,
        errorMessage: 'Não foi possível obter sugestões de destino.',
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
      'A selecionar destino ${suggestion.description}.',
      name: 'DestinationStepController',
    );
    try {
      final details = await _getDetails(suggestion.placeId);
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
      state = state.copyWith(
        isLoadingDetails: false,
        errorMessage: 'Não foi possível obter o destino selecionado.',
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
      errorMessage: null,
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
        errorMessage: 'Não foi possível atualizar o destino no mapa.',
      );
    }
  }

  void resetSelection() {
    state = state.copyWith(
      clearSelectedPlace: true,
      suggestions: <PlaceSuggestion>[],
      errorMessage: null,
    );
    developer.log(
      'Seleção de destino reiniciada.',
      name: 'DestinationStepController',
    );
  }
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
      );
    });
