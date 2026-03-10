import '../../../../core/domain/value_objects/money.dart';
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
  final Money? discountFixed;
  final CurrencyCode? uiCurrency;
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
    this.discountFixed,
    this.uiCurrency,
    this.createdAt,
    this.updatedAt,
  });
}
