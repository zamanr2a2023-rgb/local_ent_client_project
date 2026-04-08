import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/chat_sender_role.dart';
import '../../domain/entities/chat_thread.dart';
import '../../domain/entities/chat_thread_status.dart';
import '../../domain/entities/chat_thread_type.dart';

class ChatThreadFirestoreMapper {
  const ChatThreadFirestoreMapper();

  ChatThread fromJson(Map<String, dynamic> json, String id) {
    return ChatThread(
      id: id,
      type: _parseType(json['type']),
      status: _parseStatus(json['status']),
      clientId: (json['clientId'] as String?)?.trim() ?? '',
      tripId: _stringOrNull(json['tripId']),
      driverId: _stringOrNull(json['driverId']),
      createdAt: _dateOrNull(json['createdAt']),
      updatedAt: _dateOrNull(json['updatedAt']),
      lastMessageAt: _dateOrNull(json['lastMessageAt']),
      lastMessageText: _stringOrNull(json['lastMessageText']),
      lastSenderUserId: _stringOrNull(json['lastSenderUserId']),
      lastSenderRole: _parseSenderRole(json['lastSenderRole']),
      needsOpsAttention: json['needsOpsAttention'] == true,
    );
  }

  ChatThreadType _parseType(Object? value) {
    switch (_stringOrNull(value)) {
      case 'support_client_ops':
        return ChatThreadType.supportClientOps;
      case 'trip_client_driver':
        return ChatThreadType.tripClientDriver;
      default:
        return ChatThreadType.unknown;
    }
  }

  ChatThreadStatus _parseStatus(Object? value) {
    switch (_stringOrNull(value)) {
      case 'open':
        return ChatThreadStatus.open;
      case 'closed':
        return ChatThreadStatus.closed;
      default:
        return ChatThreadStatus.unknown;
    }
  }

  ChatSenderRole _parseSenderRole(Object? value) {
    switch (_stringOrNull(value)) {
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

  String? _stringOrNull(Object? value) {
    if (value is! String) {
      return null;
    }
    final normalized = value.trim();
    return normalized.isEmpty ? null : normalized;
  }
}
