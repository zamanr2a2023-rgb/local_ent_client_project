import '../../../../core/domain/value_objects/money.dart';

class ClientProfile {
  const ClientProfile({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.isActive,
    this.discountPercentGlobal,
    this.discountPercentByDistance,
    this.discountFixed,
  });

  final String id;
  final String name;
  final String phone;
  final String email;
  final bool isActive;
  final double? discountPercentGlobal;
  final double? discountPercentByDistance;
  final Money? discountFixed;
}
