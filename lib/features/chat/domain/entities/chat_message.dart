import 'chat_sender_role.dart';

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.threadId,
    required this.senderUserId,
    required this.senderRole,
    required this.senderDisplayName,
    required this.body,
    required this.createdAt,
    required this.clientMessageId,
  });

  final String id;
  final String threadId;
  final String senderUserId;
  final ChatSenderRole senderRole;
  final String senderDisplayName;
  final String body;
  final DateTime? createdAt;
  final String clientMessageId;
}
