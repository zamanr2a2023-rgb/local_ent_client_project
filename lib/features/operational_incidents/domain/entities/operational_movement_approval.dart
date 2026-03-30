import 'operational_allowed_area.dart';
import 'operational_coordinate.dart';
import 'operational_monitoring_enums.dart';

class OperationalMovementApproval {
  const OperationalMovementApproval({
    required this.id,
    required this.operationalWindowId,
    required this.operationalWindowType,
    required this.driverId,
    required this.reason,
    required this.expiresAt,
    required this.approvedBy,
    required this.approvedByRole,
    required this.status,
    this.driverName,
    this.vehicleId,
    this.vehiclePlate,
    this.tripId,
    this.destination,
    this.allowedArea,
    this.incidentId,
    this.createdAt,
  });

  final String id;
  final String operationalWindowId;
  final OperationalWindowType operationalWindowType;
  final String driverId;
  final String? driverName;
  final String? vehicleId;
  final String? vehiclePlate;
  final String? tripId;
  final String reason;
  final DateTime expiresAt;
  final OperationalCoordinate? destination;
  final OperationalAllowedArea? allowedArea;
  final String approvedBy;
  final String approvedByRole;
  final OperationalApprovalStatus status;
  final String? incidentId;
  final DateTime? createdAt;
}
