enum AdminUserPasswordHelpStatus {
  open,
  resolved,
  unknown,
}

class AdminUserPasswordHelpNote {
  const AdminUserPasswordHelpNote({
    required this.status,
    this.requestedAt,
    this.resolvedAt,
    this.updatedAt,
  });

  final AdminUserPasswordHelpStatus status;
  final DateTime? requestedAt;
  final DateTime? resolvedAt;
  final DateTime? updatedAt;
}
