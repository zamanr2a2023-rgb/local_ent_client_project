import 'profile_role.dart';

class UserProfile {
  final String uid;
  final ProfileRole role;
  final String name;
  final String phone;
  final String? photoUrl;
  final bool isActive;
  final double? discountPercentGlobal;
  final double? discountPercentByTime;
  final double? discountPercentByDistance;
  final int? discountFixedCents;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const UserProfile({
    required this.uid,
    required this.role,
    required this.name,
    required this.phone,
    required this.isActive,
    this.photoUrl,
    this.discountPercentGlobal,
    this.discountPercentByTime,
    this.discountPercentByDistance,
    this.discountFixedCents,
    this.createdAt,
    this.updatedAt,
  });
}
