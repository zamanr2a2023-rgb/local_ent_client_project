class Vehicle {
  final String id;
  final String driverId;
  final String plate;
  final String make;
  final String model;
  final String color;
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Vehicle({
    required this.id,
    required this.driverId,
    required this.plate,
    required this.make,
    required this.model,
    required this.color,
    required this.isActive,
    this.createdAt,
    this.updatedAt,
  });
}
