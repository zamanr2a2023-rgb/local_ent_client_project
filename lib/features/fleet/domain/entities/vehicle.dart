import 'vehicle_transport_type.dart';

class Vehicle {
  final String id;
  final String plate;
  final String model;
  final int capacity;
  final bool isActive;
  final String notes;
  final VehicleTransportType? defaultTransportType;
  final String? photoUrl;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Vehicle({
    required this.id,
    required this.plate,
    required this.model,
    required this.capacity,
    required this.isActive,
    required this.notes,
    required this.defaultTransportType,
    this.photoUrl,
    this.createdAt,
    this.updatedAt,
  });
}
