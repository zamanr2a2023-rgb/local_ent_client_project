class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.tripId,
    required this.senderId,
    required this.senderRole,
    required this.text,
    required this.sentAt,
  });

  final String id;
  final String tripId;
  final String senderId;
  final ChatSenderRole senderRole;
  final String text;
  final DateTime sentAt;
}

enum ChatSenderRole {
  client,
  driver,
  admin,
}
