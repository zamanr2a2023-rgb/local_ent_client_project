import 'dart:developer';

import '../entities/driver_profile.dart';
import '../repositories/user_repository.dart';

class FetchDriverProfileUseCase {
  FetchDriverProfileUseCase(this._repository);

  final UserRepository _repository;

  Future<DriverProfile> execute(String driverId) async {
    log('Fetching driver profile for driverId=$driverId.',
        name: 'FetchDriverProfileUseCase');
    return _repository.fetchDriverProfile(driverId: driverId);
  }
}
