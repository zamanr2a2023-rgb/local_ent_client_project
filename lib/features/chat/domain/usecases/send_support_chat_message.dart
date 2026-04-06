import '../repositories/chat_repository.dart';

class SendSupportChatMessage {
  const SendSupportChatMessage(this._repository);

  final ChatRepository _repository;

  Future<void> call({
    String? clientId,
    required String body,
    required String clientMessageId,
  }) {
    return _repository.sendSupportMessage(
      clientId: clientId,
      body: body,
      clientMessageId: clientMessageId,
    );
  }
}
