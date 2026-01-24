import '../../../auth/domain/entities/profile_role.dart';

class AdminUser {
  final String id;
  final String name;
  final String phone;
  final String? email;
  final ProfileRole role;
  final bool isActive;
  final bool? driverAvailability;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const AdminUser({
    required this.id,
    required this.name,
    required this.phone,
    required this.role,
    required this.isActive,
    this.email,
    this.driverAvailability,
    this.createdAt,
    this.updatedAt,
  });
}
