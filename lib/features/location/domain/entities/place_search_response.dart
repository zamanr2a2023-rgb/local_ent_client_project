import 'place_search_result.dart';

class PlaceSearchResponse {
  const PlaceSearchResponse({
    required this.results,
    this.isOffline = false,
  });

  final List<PlaceSearchResult> results;
  final bool isOffline;
}
