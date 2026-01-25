class ClientProfile {
  const ClientProfile({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.isActive,
    this.discountPercentGlobal,
    this.discountPercentByTime,
    this.discountPercentByDistance,
    this.discountFixedCents,
  });

  final String id;
  final String name;
  final String phone;
  final String email;
  final bool isActive;
  final double? discountPercentGlobal;
  final double? discountPercentByTime;
  final double? discountPercentByDistance;
  final int? discountFixedCents;
}
