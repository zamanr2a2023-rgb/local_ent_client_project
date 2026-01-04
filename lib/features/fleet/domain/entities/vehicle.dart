class Vehicle {
  const Vehicle({
    required this.id,
    required this.licensePlate,
    required this.make,
    required this.model,
    required this.color,
    required this.capacity,
  });

  final String id;
  final String licensePlate;
  final String make;
  final String model;
  final String color;
  final int capacity;

  Vehicle copyWith({
    String? licensePlate,
    String? make,
    String? model,
    String? color,
    int? capacity,
  }) {
    return Vehicle(
      id: id,
      licensePlate: licensePlate ?? this.licensePlate,
      make: make ?? this.make,
      model: model ?? this.model,
      color: color ?? this.color,
      capacity: capacity ?? this.capacity,
    );
  }
}
