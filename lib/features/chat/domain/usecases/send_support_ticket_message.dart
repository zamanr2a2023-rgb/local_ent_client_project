import '../entities/support_ticket_message_result.dart';
import '../repositories/chat_repository.dart';

class SendSupportTicketMessage {
  const SendSupportTicketMessage(this._repository);

  final ChatRepository _repository;

  Future<SupportTicketMessageResult> call({
    required String body,
    required String clientMessageId,
    String? requestId,
    String? tripId,
  }) {
    return _repository.sendSupportTicketMessage(
      body: body,
      clientMessageId: clientMessageId,
      requestId: requestId,
      tripId: tripId,
    );
  }
}
