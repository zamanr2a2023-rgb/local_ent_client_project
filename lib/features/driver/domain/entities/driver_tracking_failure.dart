enum DriverTrackingFailureReason {
  realtimeDbPermissionDenied,
}

class DriverTrackingFailure {
  const DriverTrackingFailure._({
    required this.reason,
    required this.driverId,
    required this.path,
    required this.action,
    required this.currentAuthenticatedUid,
    required this.targetUserId,
  });

  factory DriverTrackingFailure.realtimeDbPermissionDenied({
    required String driverId,
    required String path,
    required String action,
    String? currentAuthenticatedUid,
    String? targetUserId,
  }) {
    return DriverTrackingFailure._(
      reason: DriverTrackingFailureReason.realtimeDbPermissionDenied,
      driverId: driverId,
      path: path,
      action: action,
      currentAuthenticatedUid: currentAuthenticatedUid,
      targetUserId: targetUserId,
    );
  }

  final DriverTrackingFailureReason reason;
  final String driverId;
  final String path;
  final String action;
  final String? currentAuthenticatedUid;
  final String? targetUserId;

  bool get hasAuthMismatch {
    final authUid = currentAuthenticatedUid;
    final expectedUid = targetUserId;
    if (authUid == null || expectedUid == null) {
      return false;
    }
    return authUid != expectedUid;
  }
}
