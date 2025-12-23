import '../../domain/entities/chat_message.dart';

enum ChatStatus { initial, loading, success, failure }

class ChatState {
  const ChatState({
    required this.status,
    required this.messages,
    this.tripId,
    this.errorMessage,
  });

  const ChatState.initial()
    : status = ChatStatus.initial,
      messages = const [],
      tripId = null,
      errorMessage = null;

  final ChatStatus status;
  final List<ChatMessage> messages;
  final String? tripId;
  final String? errorMessage;

  ChatState copyWith({
    ChatStatus? status,
    List<ChatMessage>? messages,
    String? tripId,
    String? errorMessage,
  }) {
    return ChatState(
      status: status ?? this.status,
      messages: messages ?? this.messages,
      tripId: tripId ?? this.tripId,
      errorMessage: errorMessage,
    );
  }
}
