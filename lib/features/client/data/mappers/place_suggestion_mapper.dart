import '../../domain/entities/place_suggestion.dart';

class PlaceSuggestionMapper {
  const PlaceSuggestionMapper();

  PlaceSuggestion fromJson(Map<String, dynamic> json) {
    return PlaceSuggestion(
      placeId: json['place_id'] as String,
      description: json['description'] as String,
    );
  }
}
