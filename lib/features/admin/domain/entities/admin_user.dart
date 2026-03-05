import '../../../auth/domain/entities/profile_role.dart';
import 'admin_user_password_help_note.dart';

class AdminUser {
  final String id;
  final String name;
  final String phone;
  final String? email;
  final String? photoUrl;
  final ProfileRole role;
  final bool isActive;
  final bool? driverAvailability;
  final AdminUserPasswordHelpNote? passwordHelpNote;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const AdminUser({
    required this.id,
    required this.name,
    required this.phone,
    required this.role,
    required this.isActive,
    this.email,
    this.photoUrl,
    this.driverAvailability,
    this.passwordHelpNote,
    this.createdAt,
    this.updatedAt,
  });
}
