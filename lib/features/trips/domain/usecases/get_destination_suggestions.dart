import '../entities/destination_suggestion.dart';
import '../repositories/destination_suggestions_repository.dart';

class GetDestinationSuggestionsUseCase {
  GetDestinationSuggestionsUseCase(this._repository);

  final DestinationSuggestionsRepository _repository;

  Future<List<DestinationSuggestion>> execute() {
    return _repository.getSuggestions();
  }
}
