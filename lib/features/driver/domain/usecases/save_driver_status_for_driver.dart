import 'dart:async';
import 'dart:developer' as developer;

import '../entities/driver_status.dart';
import '../repositories/driver_presence_store.dart';
import '../repositories/driver_status_store.dart';

class SaveDriverStatusForDriver {
  const SaveDriverStatusForDriver(this._store, this._presenceStore);

  final DriverStatusStore _store;
  final DriverPresenceStore _presenceStore;

  Future<void> call(String driverId, DriverStatus status) async {
    developer.log(
      'A persistir estado completo do condutor $driverId.',
      name: 'SaveDriverStatusForDriver',
    );
    final currentStatus = await _store.fetchStatus(driverId);
    final mergedStatus = _mergeStatus(currentStatus, status);
    await _store.saveStatus(driverId, mergedStatus);
    developer.log(
      'driverStatus persistido para $driverId. A sincronizar presença em background.',
      name: 'SaveDriverStatusForDriver',
    );
    unawaited(_syncPresenceAvailability(driverId, mergedStatus.isAvailable));
  }

  Future<void> _syncPresenceAvailability(
    String driverId,
    bool isAvailable,
  ) async {
    try {
      await _presenceStore.syncAvailability(
        driverId: driverId,
        isAvailable: isAvailable,
      );
      developer.log(
        'Presença operacional sincronizada para $driverId.',
        name: 'SaveDriverStatusForDriver',
      );
    } catch (error, stackTrace) {
      developer.log(
        'Falha na sincronização secundária de presença para $driverId.',
        name: 'SaveDriverStatusForDriver',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  DriverStatus _mergeStatus(DriverStatus? current, DriverStatus incoming) {
    final resolvedIsActive = incoming.isActive ?? current?.isActive ?? true;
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
