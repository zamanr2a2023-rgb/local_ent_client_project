import '../entities/chat_ops_thread_filter.dart';
import '../entities/chat_thread.dart';
import '../repositories/chat_repository.dart';

class WatchOpsChatThreads {
  const WatchOpsChatThreads(this._repository);

  final ChatRepository _repository;

  Stream<List<ChatThread>> call({
    ChatOpsThreadFilter filter = const ChatOpsThreadFilter(),
    int limit = 50,
  }) {
    return _repository.watchOpsThreads(filter: filter, limit: limit);
  }
}
