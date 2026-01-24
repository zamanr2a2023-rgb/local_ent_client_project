import '../../../auth/domain/entities/profile_role.dart';

class AdminUserUpdate {
  final String id;
  final ProfileRole role;
  final bool isActive;
  final bool? driverAvailability;

  const AdminUserUpdate({
    required this.id,
    required this.role,
    required this.isActive,
    this.driverAvailability,
  });
}
