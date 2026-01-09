import 'dart:developer';

import '../repositories/admin_repository.dart';
import '../../../profiles/domain/repositories/user_repository.dart';

class AssignDriverToVehicleUseCase {
  AssignDriverToVehicleUseCase(
    this._adminRepository,
    this._userRepository,
  );

  final AdminRepository _adminRepository;
  final UserRepository _userRepository;

  Future<void> execute(AssignDriverToVehicleRequest request) async {
    log(
      'Assigning driverId=${request.driverId} to vehicleId=${request.vehicleId}.',
      name: 'AssignDriverToVehicleUseCase',
    );
    final profile = await _userRepository.fetchDriverProfile(
      driverId: request.driverId,
    );
    if (profile.activeTripId != null) {
      throw const DriverAssignmentNotAllowedException();
    }
    await _adminRepository.assignDriverToVehicle(
      driverId: request.driverId,
      vehicleId: request.vehicleId,
    );
  }
}

class AssignDriverToVehicleRequest {
  const AssignDriverToVehicleRequest({
    required this.driverId,
    required this.vehicleId,
  });

  final String driverId;
  final String? vehicleId;
}

class DriverAssignmentNotAllowedException implements Exception {
  const DriverAssignmentNotAllowedException();
}
