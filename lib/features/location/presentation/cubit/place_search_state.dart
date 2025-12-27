import '../../domain/entities/place_search_result.dart';

enum PlaceSearchStatus { initial, loading, success, failure }

class PlaceSearchState {
  const PlaceSearchState({
    required this.status,
    required this.results,
    this.query = '',
  });

  final PlaceSearchStatus status;
  final List<PlaceSearchResult> results;
  final String query;

  factory PlaceSearchState.initial() {
    return const PlaceSearchState(
      status: PlaceSearchStatus.initial,
      results: [],
      query: '',
    );
  }

  PlaceSearchState copyWith({
    PlaceSearchStatus? status,
    List<PlaceSearchResult>? results,
    String? query,
  }) {
    return PlaceSearchState(
      status: status ?? this.status,
      results: results ?? this.results,
      query: query ?? this.query,
    );
  }
}
