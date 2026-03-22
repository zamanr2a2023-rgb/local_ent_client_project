import 'operational_coordinate.dart';

class OperationalApprovalDraft {
  const OperationalApprovalDraft({
    required this.driverId,
    required this.reason,
    required this.expiresAt,
    this.allowedAreaCenter,
    this.allowedAreaRadiusMeters,
  });

  final String driverId;
  final String reason;
  final DateTime expiresAt;
  final OperationalCoordinate? allowedAreaCenter;
  final double? allowedAreaRadiusMeters;
}
