class AuditLogEntry {
  const AuditLogEntry({
    required this.id,
    required this.actorId,
    required this.action,
    required this.timestamp,
    this.targetId,
    this.metadata,
  });

  final String id;
  final String actorId;
  final String action;
  final String? targetId;
  final DateTime timestamp;
  final Map<String, String>? metadata;
}
