import 'support_trip_snapshot.dart';

enum SupportRequestStatus {
  open,
  resolved,
  unknown,
}

class SupportRequest {
  const SupportRequest({
    required this.id,
    required this.status,
    required this.requestedAt,
    this.userId,
    this.role,
    this.displayName,
    this.email,
    this.type,
    this.sourceType,
    this.subject,
    this.message,
    this.tripId,
    this.chatThreadId,
    this.tripSnapshot,
    this.requestedBy,
    this.resolvedAt,
    this.resolvedBy,
    this.updatedAt,
  });

  final String id;
  final String? userId;
  final String? role;
  final String? displayName;
  final String? email;
  final String? type;
  final String? sourceType;
  final String? subject;
  final String? message;
  final String? tripId;
  final String? chatThreadId;
  final SupportTripSnapshot? tripSnapshot;
  final SupportRequestStatus status;
  final DateTime? requestedAt;
  final String? requestedBy;
  final DateTime? resolvedAt;
  final String? resolvedBy;
  final DateTime? updatedAt;
}
