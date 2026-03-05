import '../../../auth/domain/entities/profile_role.dart';

class AdminDriverCardPresentation {
  const AdminDriverCardPresentation({
    required this.userId,
    required this.role,
    required this.isActive,
    required this.driverAvailability,
    required this.displayName,
    required this.contactLine,
    required this.vehicleLabel,
    required this.assignedVehicleId,
    required this.assignedVehiclePlate,
    required this.hasOpenPasswordHelp,
    required this.hasResolvedPasswordHelp,
    required this.passwordHelpRequestedAt,
    required this.shortReference,
    required this.photoUrl,
  });

  final String userId;
  final ProfileRole role;
  final bool isActive;
  final bool? driverAvailability;
  final String displayName;
  final String? contactLine;
  final String vehicleLabel;
  final String? assignedVehicleId;
  final String? assignedVehiclePlate;
  final bool hasOpenPasswordHelp;
  final bool hasResolvedPasswordHelp;
  final DateTime? passwordHelpRequestedAt;
  final String? shortReference;
  final String? photoUrl;

  bool get hasAssignedVehicle => assignedVehicleId?.trim().isNotEmpty ?? false;
}
