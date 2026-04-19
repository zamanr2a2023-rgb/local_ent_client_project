import '../../../auth/domain/entities/profile_role.dart';

class AdminUserUpdate {
  final String id;
  final String name;
  final String phone;
  final String? email;
  final String? photoUrl;
  final ProfileRole role;
  final bool isActive;
  final bool? driverAvailability;
  final String? newPassword;

  const AdminUserUpdate({
    required this.id,
    required this.name,
    required this.phone,
    required this.role,
    required this.isActive,
    this.driverAvailability,
    this.email,
    this.photoUrl,
    this.newPassword,
  });
}
