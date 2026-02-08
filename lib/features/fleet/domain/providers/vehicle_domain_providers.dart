import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../repositories/vehicle_repository.dart';
import '../services/vehicle_id_generator.dart';
import '../usecases/create_vehicle.dart';
import '../usecases/delete_vehicle.dart';
import '../usecases/get_vehicle_by_id.dart';
import '../usecases/update_vehicle.dart';
import '../usecases/upload_vehicle_photo.dart';
import '../usecases/watch_vehicles.dart';

final vehicleRepositoryProvider = Provider<VehicleRepository>((ref) {
  throw UnimplementedError('VehicleRepository deve ser fornecido.');
});

final vehicleIdGeneratorProvider = Provider<VehicleIdGenerator>((ref) {
  throw UnimplementedError('VehicleIdGenerator deve ser fornecido.');
});

final watchVehiclesProvider = Provider<WatchVehicles>((ref) {
  return WatchVehicles(ref.watch(vehicleRepositoryProvider));
});

final createVehicleProvider = Provider<CreateVehicle>((ref) {
  return CreateVehicle(
    ref.watch(vehicleRepositoryProvider),
    ref.watch(vehicleIdGeneratorProvider),
  );
});

final getVehicleByIdProvider = Provider<GetVehicleById>((ref) {
  return GetVehicleById(ref.watch(vehicleRepositoryProvider));
});

final updateVehicleProvider = Provider<UpdateVehicle>((ref) {
  return UpdateVehicle(ref.watch(vehicleRepositoryProvider));
});

final deleteVehicleProvider = Provider<DeleteVehicle>((ref) {
  return DeleteVehicle(ref.watch(vehicleRepositoryProvider));
});

final uploadVehiclePhotoProvider = Provider<UploadVehiclePhoto>((ref) {
  return UploadVehiclePhoto(ref.watch(vehicleRepositoryProvider));
});
