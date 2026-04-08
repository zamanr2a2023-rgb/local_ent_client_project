import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers/chat_domain_providers.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/entities/chat_ops_thread_filter.dart';
import '../../domain/entities/chat_thread.dart';

final chatThreadProvider = StreamProvider.family<ChatThread?, String>((
  ref,
  threadId,
) {
  return ref.watch(watchChatThreadProvider)(threadId);
});

final chatMessagesProvider = StreamProvider.family<List<ChatMessage>, String>((
  ref,
  threadId,
) {
  return ref.watch(watchChatMessagesProvider)(threadId);
});

final opsChatThreadsProvider =
    StreamProvider.family<List<ChatThread>, ChatOpsThreadFilter>((ref, filter) {
      return ref.watch(watchOpsChatThreadsProvider)(filter: filter);
    });
