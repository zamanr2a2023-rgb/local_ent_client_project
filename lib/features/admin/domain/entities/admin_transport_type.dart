class AdminTransportType {
  final String id;
  final String name;
  final String description;
  final double multiplier;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const AdminTransportType({
    required this.id,
    required this.name,
    required this.description,
    required this.multiplier,
    this.createdAt,
    this.updatedAt,
  });
}
