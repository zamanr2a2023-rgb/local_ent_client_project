import '../../domain/entities/destination_suggestion.dart';
import 'destination_suggestions_failure_reason.dart';

enum DestinationSuggestionsStatus {
  initial,
  loading,
  success,
  failure,
}

class DestinationSuggestionsState {
  const DestinationSuggestionsState({
    required this.status,
    required this.suggestions,
    this.failureReason,
  });

  final DestinationSuggestionsStatus status;
  final List<DestinationSuggestion> suggestions;
  final DestinationSuggestionsFailureReason? failureReason;

  factory DestinationSuggestionsState.initial() {
    return const DestinationSuggestionsState(
      status: DestinationSuggestionsStatus.initial,
      suggestions: [],
    );
  }

  DestinationSuggestionsState copyWith({
    DestinationSuggestionsStatus? status,
    List<DestinationSuggestion>? suggestions,
    DestinationSuggestionsFailureReason? failureReason,
  }) {
    return DestinationSuggestionsState(
      status: status ?? this.status,
      suggestions: suggestions ?? this.suggestions,
      failureReason: failureReason,
    );
  }
}
