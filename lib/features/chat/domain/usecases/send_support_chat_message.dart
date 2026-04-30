import '../repositories/chat_repository.dart';

class SendSupportChatMessage {
  const SendSupportChatMessage(this._repository);

  final ChatRepository _repository;

  Future<void> call({
    required String body,
    required String clientMessageId,
    String? clientId,
  }) {
    return _repository.sendSupportMessage(
      body: body,
      clientMessageId: clientMessageId,
      clientId: clientId,
    );
  }
}
