import 'dart:developer';

import '../repositories/drivers_repository.dart';

class SetDriverAvailabilityUseCase {
  SetDriverAvailabilityUseCase(this._repository);

  final DriversRepository _repository;

  Future<void> execute({
    required String driverId,
    required bool isAvailable,
  }) async {
    log(
      'Setting driver availability for driverId=$driverId, isAvailable=$isAvailable.',
      name: 'SetDriverAvailabilityUseCase',
    );
    try {
      await _repository.setDriverAvailability(
        driverId: driverId,
        isAvailable: isAvailable,
      );
      log(
        'Driver availability updated for driverId=$driverId.',
        name: 'SetDriverAvailabilityUseCase',
      );
    } catch (error, stackTrace) {
      log(
        'Failed to update driver availability for driverId=$driverId.',
        name: 'SetDriverAvailabilityUseCase',
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }
}
