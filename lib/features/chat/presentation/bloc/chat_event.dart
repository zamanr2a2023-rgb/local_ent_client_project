import '../../domain/entities/chat_message.dart';

sealed class ChatEvent {
  const ChatEvent();
}

class ChatStarted extends ChatEvent {
  const ChatStarted(this.tripId);

  final String tripId;
}

class MessageSent extends ChatEvent {
  const MessageSent({
    required this.tripId,
    required this.text,
  });

  final String tripId;
  final String text;
}

class ChatMessagesUpdated extends ChatEvent {
  const ChatMessagesUpdated(this.messages);

  final List<ChatMessage> messages;
}

class ChatFailed extends ChatEvent {
  const ChatFailed(this.message);

  final String message;
}
