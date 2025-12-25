import 'dart:developer';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/usecases/get_destination_suggestions.dart';
import 'destination_suggestions_failure_reason.dart';
import 'destination_suggestions_state.dart';

class DestinationSuggestionsCubit extends Cubit<DestinationSuggestionsState> {
  DestinationSuggestionsCubit({
    required GetDestinationSuggestionsUseCase getDestinationSuggestionsUseCase,
  }) : _getDestinationSuggestionsUseCase = getDestinationSuggestionsUseCase,
       super(DestinationSuggestionsState.initial());

  final GetDestinationSuggestionsUseCase _getDestinationSuggestionsUseCase;

  Future<void> load() async {
    if (state.status == DestinationSuggestionsStatus.loading) {
      return;
    }
    emit(state.copyWith(status: DestinationSuggestionsStatus.loading));
    try {
      final suggestions = await _getDestinationSuggestionsUseCase.execute();
      emit(
        state.copyWith(
          status: DestinationSuggestionsStatus.success,
          suggestions: suggestions,
          failureReason: null,
        ),
      );
      log(
        'Loaded ${suggestions.length} destination suggestions.',
        name: 'DestinationSuggestionsCubit',
      );
    } catch (error, stackTrace) {
      log(
        'Destination suggestions load failed.',
        name: 'DestinationSuggestionsCubit',
        error: error,
        stackTrace: stackTrace,
      );
      emit(
        state.copyWith(
          status: DestinationSuggestionsStatus.failure,
          failureReason: DestinationSuggestionsFailureReason.loadFailed,
        ),
      );
    }
  }
}
