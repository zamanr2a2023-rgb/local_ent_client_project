import 'dart:developer';

import '../../domain/entities/destination_suggestion.dart';
import '../../domain/repositories/destination_suggestions_repository.dart';
import '../datasources/local_destination_suggestions_data_source.dart';

class DestinationSuggestionsRepositoryFakeImpl
    implements DestinationSuggestionsRepository {
  DestinationSuggestionsRepositoryFakeImpl(this._dataSource);

  final LocalDestinationSuggestionsDataSource _dataSource;

  @override
  Future<List<DestinationSuggestion>> getSuggestions() async {
    log(
      'Fetching destination suggestions.',
      name: 'DestinationSuggestionsRepository',
    );
    return _dataSource.loadSuggestions();
  }
}
