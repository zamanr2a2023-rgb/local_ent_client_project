import 'dart:async';
import 'dart:developer';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/usecases/search_places.dart';
import 'place_search_state.dart';

class PlaceSearchCubit extends Cubit<PlaceSearchState> {
  PlaceSearchCubit({required SearchPlacesUseCase searchPlacesUseCase})
      : _searchPlacesUseCase = searchPlacesUseCase,
        super(PlaceSearchState.initial());

  final SearchPlacesUseCase _searchPlacesUseCase;
  Timer? _debounce;

  void search({required String query, required String locale}) {
    final trimmedQuery = query.trim();
    if (trimmedQuery.isEmpty) {
      _debounce?.cancel();
      emit(PlaceSearchState.initial());
      return;
    }

    _debounce?.cancel();
    emit(
      state.copyWith(
        status: PlaceSearchStatus.loading,
        query: trimmedQuery,
        results: const [],
      ),
    );
    _debounce = Timer(const Duration(milliseconds: 320), () async {
      try {
        log(
          'PlaceSearchCubit: searching for "$trimmedQuery".',
          name: 'PlaceSearchCubit',
        );
        final response = await _searchPlacesUseCase.execute(
          query: trimmedQuery,
          locale: locale,
        );
        emit(
          state.copyWith(
            status: PlaceSearchStatus.success,
            results: response.results,
            query: trimmedQuery,
          ),
        );
        log(
          'PlaceSearchCubit: found ${response.results.length} matches.',
          name: 'PlaceSearchCubit',
        );
      } catch (error, stackTrace) {
        log(
          'PlaceSearchCubit: search failed.',
          name: 'PlaceSearchCubit',
          error: error,
          stackTrace: stackTrace,
        );
        emit(state.copyWith(status: PlaceSearchStatus.failure));
      }
    });
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    return super.close();
  }
}
