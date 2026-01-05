import 'dart:developer';

import '../entities/driver_profile.dart';
import '../repositories/user_repository.dart';

class UpdateDriverAvailabilityUseCase {
  UpdateDriverAvailabilityUseCase(this._repository);

  final UserRepository _repository;

  Future<DriverProfile> execute({
    required String driverId,
    required DriverAvailability availability,
  }) async {
    log(
      'Updating driver availability for driverId=$driverId to ${availability.name}.',
      name: 'UpdateDriverAvailabilityUseCase',
    );
    final profile = await _repository.fetchDriverProfile(driverId: driverId);
    return _repository.updateDriverProfile(
      profile: profile.copyWith(availability: availability),
    );
  }
}
