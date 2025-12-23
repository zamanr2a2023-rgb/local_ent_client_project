import '../entities/chat_message.dart';

abstract class ChatRepository {
  Stream<List<ChatMessage>> watchMessages(String tripId);

  Future<void> sendMessage(ChatMessage message);
}
