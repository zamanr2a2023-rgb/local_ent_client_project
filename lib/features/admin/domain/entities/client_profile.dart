class ClientProfile {
  const ClientProfile({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.isActive,
  });

  final String id;
  final String name;
  final String phone;
  final String email;
  final bool isActive;
}
