import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/chat_message.dart';
import '../../domain/entities/chat_sender_role.dart';

class ChatMessageFirestoreMapper {
  const ChatMessageFirestoreMapper();

  ChatMessage fromJson(Map<String, dynamic> json, String id) {
    return ChatMessage(
      id: id,
      threadId: (json['threadId'] as String?)?.trim() ?? '',
      senderUserId: (json['senderUserId'] as String?)?.trim() ?? '',
      senderRole: _parseSenderRole(json['senderRole']),
      senderDisplayName: (json['senderDisplayName'] as String?)?.trim() ?? '',
      body: (json['body'] as String?)?.trim() ?? '',
      createdAt: _dateOrNull(json['createdAt']),
      clientMessageId: (json['clientMessageId'] as String?)?.trim() ?? '',
    );
  }

  ChatSenderRole _parseSenderRole(Object? value) {
    switch ((value as String?)?.trim()) {
      case 'client':
        return ChatSenderRole.client;
      case 'driver':
        return ChatSenderRole.driver;
      case 'admin':
        return ChatSenderRole.admin;
      case 'manager':
        return ChatSenderRole.manager;
      case 'ops':
        return ChatSenderRole.ops;
      case 'system':
        return ChatSenderRole.system;
      default:
        return ChatSenderRole.unknown;
    }
  }

  DateTime? _dateOrNull(Object? value) {
    if (value is Timestamp) {
      return value.toDate();
    }
    if (value is DateTime) {
      return value;
    }
    return null;
  }
}
