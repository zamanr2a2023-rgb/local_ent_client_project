class RealtimeDbPermissionDeniedException implements Exception {
  const RealtimeDbPermissionDeniedException({
    required this.action,
    required this.path,
    required this.currentAuthenticatedUid,
    required this.targetUserId,
  });

  final String action;
  final String path;
  final String? currentAuthenticatedUid;
  final String? targetUserId;

  bool get hasAuthMismatch {
    final authUid = currentAuthenticatedUid?.trim();
    final targetUid = targetUserId?.trim();
    if (authUid == null || authUid.isEmpty) {
      return false;
    }
    if (targetUid == null || targetUid.isEmpty) {
      return false;
    }
    return authUid != targetUid;
  }

  @override
  String toString() {
    final authUid = currentAuthenticatedUid ?? 'none';
    final targetUid = targetUserId ?? 'unknown';
    return 'RealtimeDbPermissionDeniedException(action: $action, path: $path, '
        'currentAuthenticatedUid: $authUid, targetUserId: $targetUid, '
        'hasAuthMismatch: $hasAuthMismatch)';
  }
}
