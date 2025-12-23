import 'dart:async';
import 'dart:developer';

import '../../domain/entities/chat_message.dart';
import '../../domain/repositories/chat_repository.dart';

class ChatRepositoryFakeImpl implements ChatRepository {
  final Map<String, List<ChatMessage>> _messagesByTrip = {};
  final Map<String, StreamController<List<ChatMessage>>> _controllers = {};

  @override
  Stream<List<ChatMessage>> watchMessages(String tripId) {
    final controller = _controllers.putIfAbsent(
      tripId,
      () => StreamController<List<ChatMessage>>.broadcast(),
    );
    scheduleMicrotask(() {
      if (!controller.isClosed) {
        controller.add(_messagesByTrip[tripId] ?? const []);
      }
    });
    log('Watching chat messages for tripId=$tripId.', name: 'ChatRepository');
    return controller.stream;
  }

  @override
  Future<void> sendMessage(ChatMessage message) async {
    log(
      'Sending chat message ${message.id} for tripId=${message.tripId}.',
      name: 'ChatRepository',
    );
    final updated = List<ChatMessage>.from(
      _messagesByTrip[message.tripId] ?? const [],
    )..add(message);
    updated.sort((a, b) => a.sentAt.compareTo(b.sentAt));
    _messagesByTrip[message.tripId] = updated;

    final controller = _controllers.putIfAbsent(
      message.tripId,
      () => StreamController<List<ChatMessage>>.broadcast(),
    );
    controller.add(List<ChatMessage>.from(updated));
  }
}
