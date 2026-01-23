import 'profile_role.dart';

class UserProfile {
  final String uid;
  final ProfileRole role;
  final String name;
  final String phone;
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const UserProfile({
    required this.uid,
    required this.role,
    required this.name,
    required this.phone,
    required this.isActive,
    this.createdAt,
    this.updatedAt,
  });
}
