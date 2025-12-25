import 'dart:developer';

import '../../domain/entities/destination_suggestion.dart';

class LocalDestinationSuggestionsDataSource {
  List<DestinationSuggestion> loadSuggestions() {
    log(
      'Loading local destination suggestions.',
      name: 'DestinationSuggestionsDataSource',
    );
    return const [
      DestinationSuggestion(
        id: 'recent-home',
        category: DestinationSuggestionCategory.recent,
        type: DestinationSuggestionType.home,
      ),
      DestinationSuggestion(
        id: 'recent-work',
        category: DestinationSuggestionCategory.recent,
        type: DestinationSuggestionType.work,
      ),
      DestinationSuggestion(
        id: 'suggested-airport',
        category: DestinationSuggestionCategory.suggested,
        type: DestinationSuggestionType.airport,
      ),
      DestinationSuggestion(
        id: 'suggested-city-center',
        category: DestinationSuggestionCategory.suggested,
        type: DestinationSuggestionType.cityCenter,
      ),
      DestinationSuggestion(
        id: 'suggested-train',
        category: DestinationSuggestionCategory.suggested,
        type: DestinationSuggestionType.trainStation,
      ),
    ];
  }
}
