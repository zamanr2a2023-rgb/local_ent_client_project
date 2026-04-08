import '../repositories/chat_repository.dart';

class SendTripChatMessage {
  const SendTripChatMessage(this._repository);

  final ChatRepository _repository;

  Future<void> call({
    required String tripId,
    required String body,
    required String clientMessageId,
  }) {
    return _repository.sendTripMessage(
      tripId: tripId,
      body: body,
      clientMessageId: clientMessageId,
    );
  }
}
