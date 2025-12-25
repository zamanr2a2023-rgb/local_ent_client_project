import '../entities/destination_suggestion.dart';

abstract class DestinationSuggestionsRepository {
  Future<List<DestinationSuggestion>> getSuggestions();
}
