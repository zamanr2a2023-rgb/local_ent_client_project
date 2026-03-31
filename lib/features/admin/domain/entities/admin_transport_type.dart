import '../../../../core/domain/value_objects/money.dart';

class AdminTransportType {
  final String id;
  final String name;
  final String description;
  final Money? baseFare;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const AdminTransportType({
    required this.id,
    required this.name,
    required this.description,
    this.baseFare,
    this.createdAt,
    this.updatedAt,
  });

  AdminTransportType copyWith({
    String? id,
    String? name,
    String? description,
    Money? baseFare,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool clearBaseFare = false,
  }) {
    return AdminTransportType(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      baseFare: clearBaseFare ? null : (baseFare ?? this.baseFare),
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
