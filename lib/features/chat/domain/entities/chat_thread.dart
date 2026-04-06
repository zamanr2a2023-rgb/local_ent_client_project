import 'chat_sender_role.dart';
import 'chat_thread_status.dart';
import 'chat_thread_type.dart';

class ChatThread {
  const ChatThread({
    required this.id,
    required this.type,
    required this.status,
    required this.clientId,
    required this.createdAt,
    required this.updatedAt,
    required this.lastMessageAt,
    required this.needsOpsAttention,
    this.tripId,
    this.driverId,
    this.lastMessageText,
    this.lastSenderUserId,
    this.lastSenderRole = ChatSenderRole.unknown,
  });

  final String id;
  final ChatThreadType type;
  final ChatThreadStatus status;
  final String clientId;
  final String? tripId;
  final String? driverId;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? lastMessageAt;
  final String? lastMessageText;
  final String? lastSenderUserId;
  final ChatSenderRole lastSenderRole;
  final bool needsOpsAttention;

  bool get isOpen => status == ChatThreadStatus.open;
}
