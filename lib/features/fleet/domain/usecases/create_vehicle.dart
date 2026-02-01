import '../entities/vehicle.dart';
import '../entities/vehicle_draft.dart';
import '../repositories/vehicle_repository.dart';
import '../services/vehicle_id_generator.dart';

class CreateVehicle {
  CreateVehicle(this.repository, this.idGenerator);

  final VehicleRepository repository;
  final VehicleIdGenerator idGenerator;

  Future<String> call(VehicleDraft draft) {
    final id = idGenerator.generateVehicleId();
    final vehicle = Vehicle(
      id: id,
      plate: draft.plate,
      model: draft.model,
      capacity: draft.capacity,
      isActive: draft.isActive,
      notes: draft.notes,
      defaultTransportType: draft.defaultTransportType,
      photoUrl: draft.photoUrl,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    return repository.createVehicle(vehicle).then((_) => id);
  }
}
