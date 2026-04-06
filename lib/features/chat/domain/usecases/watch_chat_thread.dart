import '../entities/chat_thread.dart';
import '../repositories/chat_repository.dart';

class WatchChatThread {
  const WatchChatThread(this._repository);

  final ChatRepository _repository;

  Stream<ChatThread?> call(String threadId) {
    return _repository.watchThread(threadId);
  }
}
