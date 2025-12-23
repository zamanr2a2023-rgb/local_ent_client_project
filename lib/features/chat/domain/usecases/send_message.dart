import 'dart:developer';

import '../entities/chat_message.dart';
import '../repositories/chat_repository.dart';

class SendMessageUseCase {
  SendMessageUseCase(this._repository);

  final ChatRepository _repository;

  Future<void> execute(ChatMessage message) {
    log(
      'Sending message ${message.id} for tripId=${message.tripId}.',
      name: 'SendMessageUseCase',
    );
    return _repository.sendMessage(message);
  }
}
