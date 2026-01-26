import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/place_details.dart';
import '../../domain/entities/place_suggestion.dart';
import '../../domain/providers/client_domain_providers.dart';
import '../../domain/usecases/get_place_details.dart';
import '../../domain/usecases/get_place_suggestions.dart';

class DestinationStepState {
  const DestinationStepState({
    required this.query,
    required this.isLoadingSuggestions,
    required this.isLoadingDetails,
    required this.suggestions,
    required this.selectedPlace,
    required this.errorMessage,
  });

  final String query;
  final bool isLoadingSuggestions;
  final bool isLoadingDetails;
  final List<PlaceSuggestion> suggestions;
  final PlaceDetails? selectedPlace;
  final String? errorMessage;

  DestinationStepState copyWith({
    String? query,
    bool? isLoadingSuggestions,
    bool? isLoadingDetails,
    List<PlaceSuggestion>? suggestions,
    PlaceDetails? selectedPlace,
    bool clearSelectedPlace = false,
    String? errorMessage,
  }) {
    return DestinationStepState(
      query: query ?? this.query,
      isLoadingSuggestions:
          isLoadingSuggestions ?? this.isLoadingSuggestions,
      isLoadingDetails: isLoadingDetails ?? this.isLoadingDetails,
      suggestions: suggestions ?? this.suggestions,
      selectedPlace:
          clearSelectedPlace ? null : selectedPlace ?? this.selectedPlace,
      errorMessage: errorMessage,
    );
  }
}

class DestinationStepController extends StateNotifier<DestinationStepState> {
  DestinationStepController(this._getSuggestions, this._getDetails)
      : super(
          const DestinationStepState(
            query: '',
            isLoadingSuggestions: false,
            isLoadingDetails: false,
            suggestions: <PlaceSuggestion>[],
            selectedPlace: null,
            errorMessage: null,
          ),
        );

  final GetPlaceSuggestions _getSuggestions;
  final GetPlaceDetails _getDetails;
  Timer? _suggestionsDebounce;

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

final destinationStepProvider = StateNotifierProvider.autoDispose<
    DestinationStepController, DestinationStepState>((ref) {
  return DestinationStepController(
    ref.watch(getPlaceSuggestionsProvider),
    ref.watch(getPlaceDetailsProvider),
  );
});
