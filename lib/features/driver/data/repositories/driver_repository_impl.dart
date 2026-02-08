import 'dart:developer' as developer;

import '../../domain/entities/driver_status.dart';
import '../../domain/repositories/driver_repository.dart';

class DriverRepositoryImpl implements DriverRepository {
  @override
  Future<DriverStatus> fetchStatus() async {
    developer.log(
      'A carregar estado de motorista.',
      name: 'DriverRepositoryImpl',
    );
    return const DriverStatus(
      isAvailable: true,
      isActive: true,
      availabilityEnabled: true,
      isBusy: false,
    );
  }
}
