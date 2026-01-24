import 'vehicle_transport_type.dart';

class VehicleDraft {
  final String plate;
  final String model;
  final int capacity;
  final bool isActive;
  final String notes;
  final VehicleTransportType? defaultTransportType;

  const VehicleDraft({
    required this.plate,
    required this.model,
    required this.capacity,
    required this.isActive,
    required this.notes,
    required this.defaultTransportType,
  });
}
