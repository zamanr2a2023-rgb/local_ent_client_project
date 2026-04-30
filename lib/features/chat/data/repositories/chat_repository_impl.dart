import 'dart:developer' as developer;

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/data/firebase/firestore_service.dart';
import '../../../../core/data/firebase/functions_service.dart';
import '../../domain/entities/chat_ops_thread_filter.dart';
import '../../domain/entities/chat_thread.dart';
import '../../domain/entities/chat_thread_type.dart';
import '../../domain/repositories/chat_repository.dart';
import '../../domain/entities/support_ticket_message_result.dart';
import '../mappers/chat_message_firestore_mapper.dart';
import '../mappers/chat_thread_firestore_mapper.dart';
import '../../domain/entities/chat_message.dart';

class ChatRepositoryImpl implements ChatRepository {
  ChatRepositoryImpl(
    this._firestoreService,
    this._functionsService,
    this._threadMapper,
    this._messageMapper,
  );

  final FirestoreService _firestoreService;
  final FunctionsService _functionsService;
  final ChatThreadFirestoreMapper _threadMapper;
  final ChatMessageFirestoreMapper _messageMapper;

  @override
  Stream<ChatThread?> watchThread(String threadId) {
    final normalizedThreadId = threadId.trim();
    developer.log(
      'A observar thread de chat $normalizedThreadId.',
      name: 'ChatRepositoryImpl',
    );
    return _firestoreService.streamDocument(
      path: 'chatThreads/$normalizedThreadId',
      fromFirestore: (json) => _threadMapper.fromJson(json, normalizedThreadId),
    );
  }

  @override
  Stream<List<ChatMessage>> watchMessages(String threadId, {int limit = 100}) {
    final normalizedThreadId = threadId.trim();
    developer.log(
      'A observar mensagens da thread $normalizedThreadId.',
      name: 'ChatRepositoryImpl',
    );
    return _firestoreService.streamCollection(
      path: 'chatThreads/$normalizedThreadId/chatMessages',
      queryBuilder: (collection) =>
          collection.orderBy('createdAt').limit(limit),
      fromFirestore: _messageMapper.fromJson,
    );
  }

  @override
  Stream<List<ChatThread>> watchOpsThreads({
    ChatOpsThreadFilter filter = const ChatOpsThreadFilter(),
    int limit = 50,
  }) {
    developer.log(
      'A observar inbox operacional de chat.',
      name: 'ChatRepositoryImpl',
    );
    return _firestoreService.streamCollection(
      path: 'chatThreads',
      queryBuilder: (collection) {
        Query<Map<String, dynamic>> query = collection;
        if (filter.type != null && filter.type != ChatThreadType.unknown) {
          query = query.where(
            'type',
            isEqualTo: _threadTypeValue(filter.type!),
          );
        }
        if (filter.onlyNeedsAttention) {
          query = query.where('needsOpsAttention', isEqualTo: true);
        }
        return query.orderBy('lastMessageAt', descending: true).limit(limit);
      },
      fromFirestore: _threadMapper.fromJson,
    );
  }

  @override
  Future<void> sendTripMessage({
    required String tripId,
    required String body,
    required String clientMessageId,
  }) async {
    developer.log(
      'A enviar mensagem da viagem $tripId.',
      name: 'ChatRepositoryImpl',
    );
    await _functionsService.call<void>(
      name: 'sendTripChatMessage',
      parameters: <String, dynamic>{
        'tripId': tripId.trim(),
        'body': body.trim(),
        'clientMessageId': clientMessageId.trim(),
      },
    );
  }

  @override
  Future<void> sendSupportMessage({
    required String body,
    required String clientMessageId,
    String? clientId,
  }) async {
    final normalizedClientId = clientId?.trim();
    developer.log(
      normalizedClientId == null || normalizedClientId.isEmpty
          ? 'A enviar mensagem de suporte do cliente autenticado.'
          : 'A enviar mensagem de suporte para cliente $normalizedClientId.',
      name: 'ChatRepositoryImpl',
    );
    await _functionsService.call<void>(
      name: 'sendSupportChatMessage',
      parameters: <String, dynamic>{
        'body': body.trim(),
        'clientMessageId': clientMessageId.trim(),
        if (normalizedClientId != null && normalizedClientId.isNotEmpty)
          'clientId': normalizedClientId,
      },
    );
  }

  @override
  Future<SupportTicketMessageResult> sendSupportTicketMessage({
    required String body,
    required String clientMessageId,
    String? requestId,
    String? tripId,
  }) async {
    final normalizedRequestId = requestId?.trim();
    final normalizedTripId = tripId?.trim();
    developer.log(
      'A enviar mensagem de ticket de suporte. '
      'requestId=${normalizedRequestId ?? 'novo'} '
      'tripId=${normalizedTripId ?? 'sem viagem'}.',
      name: 'ChatRepositoryImpl',
    );
    final response = await _functionsService.call<Map<String, dynamic>>(
      name: 'sendSupportTicketMessage',
      parameters: <String, dynamic>{
        'body': body.trim(),
        'clientMessageId': clientMessageId.trim(),
        if (normalizedRequestId != null && normalizedRequestId.isNotEmpty)
          'requestId': normalizedRequestId,
        if (normalizedTripId != null && normalizedTripId.isNotEmpty)
          'tripId': normalizedTripId,
      },
    );
    final payload = response ?? <String, dynamic>{};
    return SupportTicketMessageResult(
      requestId: (payload['requestId'] as String?)?.trim() ?? '',
      threadId: (payload['threadId'] as String?)?.trim() ?? '',
      messageId: (payload['messageId'] as String?)?.trim() ?? '',
      duplicated: payload['duplicated'] == true,
    );
  }

  String _threadTypeValue(ChatThreadType type) {
    switch (type) {
      case ChatThreadType.supportClientOps:
        return 'support_client_ops';
      case ChatThreadType.tripClientDriver:
        return 'trip_client_driver';
      case ChatThreadType.unknown:
        return 'unknown';
    }
  }
}
