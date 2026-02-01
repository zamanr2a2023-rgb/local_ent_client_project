import 'dart:developer' as developer;

import '../entities/driver_status.dart';
import '../repositories/driver_status_store.dart';

class SaveDriverStatusForDriver {
  const SaveDriverStatusForDriver(this._store);

  final DriverStatusStore _store;

  Future<void> call(String driverId, DriverStatus status) async {
    developer.log(
      'A persistir estado completo do condutor $driverId.',
      name: 'SaveDriverStatusForDriver',
    );
    final currentStatus = await _store.fetchStatus(driverId);
    final mergedStatus = _mergeStatus(currentStatus, status);
    return _store.saveStatus(driverId, mergedStatus);
  }

  DriverStatus _mergeStatus(DriverStatus? current, DriverStatus incoming) {
    if (current == null) {
      return incoming;
    }
    return DriverStatus(
      isAvailable: incoming.isAvailable,
      isActive: incoming.isActive ?? current.isActive,
      availabilityEnabled:
          incoming.availabilityEnabled ?? current.availabilityEnabled,
      vehicleId: incoming.vehicleId ?? current.vehicleId,
      lastSeenAt: incoming.lastSeenAt ?? current.lastSeenAt,
      currentTripId: incoming.currentTripId ?? current.currentTripId,
      isBusy: incoming.isBusy ?? current.isBusy,
    );
  }
}
