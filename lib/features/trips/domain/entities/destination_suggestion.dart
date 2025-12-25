enum DestinationSuggestionCategory {
  recent,
  suggested,
}

enum DestinationSuggestionType {
  home,
  work,
  airport,
  cityCenter,
  trainStation,
}

class DestinationSuggestion {
  const DestinationSuggestion({
    required this.id,
    required this.category,
    required this.type,
  });

  final String id;
  final DestinationSuggestionCategory category;
  final DestinationSuggestionType type;
}
