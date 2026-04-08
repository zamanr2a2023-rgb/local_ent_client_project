import '../entities/chat_message.dart';
import '../repositories/chat_repository.dart';

class WatchChatMessages {
  const WatchChatMessages(this._repository);

  final ChatRepository _repository;

  Stream<List<ChatMessage>> call(
    String threadId, {
    int limit = 100,
  }) {
    return _repository.watchMessages(threadId, limit: limit);
  }
}
