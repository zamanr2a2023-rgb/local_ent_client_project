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
    final resolvedIsActive =
        incoming.isActive ?? current?.isActive ?? true;
    final resolvedAvailabilityEnabled =
        incoming.availabilityEnabled ?? current?.availabilityEnabled ?? true;
    if (current == null) {
      return DriverStatus(
        isAvailable: incoming.isAvailable,
        isActive: resolvedIsActive,
        availabilityEnabled: resolvedAvailabilityEnabled,
        vehicleId: incoming.vehicleId,
        lastSeenAt: incoming.lastSeenAt,
        currentTripId: incoming.currentTripId,
        isBusy: incoming.isBusy,
      );
    }
    return DriverStatus(
      isAvailable: incoming.isAvailable,
      isActive: resolvedIsActive,
      availabilityEnabled: resolvedAvailabilityEnabled,
      vehicleId: incoming.vehicleId ?? current.vehicleId,
      lastSeenAt: incoming.lastSeenAt ?? current.lastSeenAt,
      currentTripId: incoming.currentTripId ?? current.currentTripId,
      isBusy: incoming.isBusy ?? current.isBusy,
    );
  }
}
