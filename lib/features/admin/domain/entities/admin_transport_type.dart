class AdminTransportType {
  final String id;
  final String name;
  final String description;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const AdminTransportType({
    required this.id,
    required this.name,
    required this.description,
    this.createdAt,
    this.updatedAt,
  });
}
