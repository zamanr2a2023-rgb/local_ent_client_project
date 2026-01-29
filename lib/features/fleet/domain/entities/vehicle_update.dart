import 'vehicle_transport_type.dart';

class VehicleUpdate {
  final String id;
  final String plate;
  final String model;
  final int capacity;
  final bool isActive;
  final String notes;
  final VehicleTransportType? defaultTransportType;
  final String? photoUrl;

  const VehicleUpdate({
    required this.id,
    required this.plate,
    required this.model,
    required this.capacity,
    required this.isActive,
    required this.notes,
    required this.defaultTransportType,
    this.photoUrl,
  });
}
