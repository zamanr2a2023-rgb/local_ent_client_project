import 'dart:developer';

import '../entities/chat_message.dart';
import '../repositories/chat_repository.dart';

class WatchMessagesUseCase {
  WatchMessagesUseCase(this._repository);

  final ChatRepository _repository;

  Stream<List<ChatMessage>> execute(String tripId) {
    log('Watching messages for tripId=$tripId.', name: 'WatchMessagesUseCase');
    return _repository.watchMessages(tripId).handleError(
      (error, stackTrace) {
        log(
          'Chat stream failed for tripId=$tripId.',
          name: 'WatchMessagesUseCase',
          error: error,
          stackTrace: stackTrace,
        );
      },
    );
  }
}
