import '../../domain/entities/chat_message.dart';
import 'chat_failure_reason.dart';

enum ChatStatus { initial, loading, success, failure }

class ChatState {
  const ChatState({
    required this.status,
    required this.messages,
    this.tripId,
    this.failureReason,
  });

  const ChatState.initial()
    : status = ChatStatus.initial,
      messages = const [],
      tripId = null,
      failureReason = null;

  final ChatStatus status;
  final List<ChatMessage> messages;
  final String? tripId;
  final ChatFailureReason? failureReason;

  ChatState copyWith({
    ChatStatus? status,
    List<ChatMessage>? messages,
    String? tripId,
    ChatFailureReason? failureReason,
  }) {
    return ChatState(
      status: status ?? this.status,
      messages: messages ?? this.messages,
      tripId: tripId ?? this.tripId,
      failureReason: failureReason,
    );
  }
}
