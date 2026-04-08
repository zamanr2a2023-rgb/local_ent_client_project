import 'chat_thread_type.dart';

class ChatOpsThreadFilter {
  const ChatOpsThreadFilter({
    this.type,
    this.onlyNeedsAttention = false,
  });

  final ChatThreadType? type;
  final bool onlyNeedsAttention;
}
