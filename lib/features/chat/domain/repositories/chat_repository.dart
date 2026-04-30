import '../entities/chat_message.dart';
import '../entities/chat_ops_thread_filter.dart';
import '../entities/chat_thread.dart';
import '../entities/support_ticket_message_result.dart';

abstract class ChatRepository {
  Stream<ChatThread?> watchThread(String threadId);

  Stream<List<ChatMessage>> watchMessages(
    String threadId, {
    int limit = 100,
  });

  Stream<List<ChatThread>> watchOpsThreads({
    ChatOpsThreadFilter filter = const ChatOpsThreadFilter(),
    int limit = 50,
  });

  Future<void> sendTripMessage({
    required String tripId,
    required String body,
    required String clientMessageId,
  });

  Future<void> sendSupportMessage({
    required String body,
    required String clientMessageId,
    String? clientId,
  });

  Future<SupportTicketMessageResult> sendSupportTicketMessage({
    required String body,
    required String clientMessageId,
    String? requestId,
    String? tripId,
  });
}
