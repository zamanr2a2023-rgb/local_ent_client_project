import '../../../auth/domain/entities/profile_role.dart';

class AdminUserDraft {
  final String name;
  final String email;
  final String password;
  final String phone;
  final ProfileRole role;
  final bool isActive;
  final bool driverAvailability;

  const AdminUserDraft({
    required this.name,
    required this.email,
    required this.password,
    required this.phone,
    required this.role,
    required this.isActive,
    required this.driverAvailability,
  });
}
