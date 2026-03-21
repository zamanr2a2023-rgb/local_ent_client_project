class AuditSubjectIdentity {
  const AuditSubjectIdentity({
    this.displayName,
    this.email,
  });

  final String? displayName;
  final String? email;

  bool get isEmpty {
    final normalizedName = displayName?.trim() ?? '';
    final normalizedEmail = email?.trim() ?? '';
    return normalizedName.isEmpty && normalizedEmail.isEmpty;
  }
}
