class OperationalIncidentEvent {
  const OperationalIncidentEvent({
    required this.id,
    required this.action,
    required this.actorId,
    required this.actorRole,
    required this.createdAt,
    this.note,
    this.metadata,
  });

  final String id;
  final String action;
  final String actorId;
  final String actorRole;
  final DateTime createdAt;
  final String? note;
  final Map<String, dynamic>? metadata;
}
