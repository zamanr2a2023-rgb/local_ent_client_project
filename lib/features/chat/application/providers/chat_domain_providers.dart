import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/repositories/chat_repository.dart';
import '../../domain/usecases/send_trip_chat_message.dart';
import '../../domain/usecases/send_support_chat_message.dart';
import '../../domain/usecases/send_support_ticket_message.dart';
import '../../domain/usecases/watch_chat_messages.dart';
import '../../domain/usecases/watch_chat_thread.dart';
import '../../domain/usecases/watch_ops_chat_threads.dart';

final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  throw UnimplementedError('ChatRepository deve ser fornecido.');
});

final watchChatThreadProvider = Provider<WatchChatThread>((ref) {
  return WatchChatThread(ref.watch(chatRepositoryProvider));
});

final watchChatMessagesProvider = Provider<WatchChatMessages>((ref) {
  return WatchChatMessages(ref.watch(chatRepositoryProvider));
});

final watchOpsChatThreadsProvider = Provider<WatchOpsChatThreads>((ref) {
  return WatchOpsChatThreads(ref.watch(chatRepositoryProvider));
});

final sendTripChatMessageProvider = Provider<SendTripChatMessage>((ref) {
  return SendTripChatMessage(ref.watch(chatRepositoryProvider));
});

final sendSupportChatMessageProvider = Provider<SendSupportChatMessage>((ref) {
  return SendSupportChatMessage(ref.watch(chatRepositoryProvider));
});

final sendSupportTicketMessageProvider = Provider<SendSupportTicketMessage>((
  ref,
) {
  return SendSupportTicketMessage(ref.watch(chatRepositoryProvider));
});
