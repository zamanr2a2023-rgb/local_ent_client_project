import '../entities/trip_metering_snapshot.dart';

class TripMeteringSnapshotWritePolicy {
  const TripMeteringSnapshotWritePolicy();

  static const Duration _minWriteInterval = Duration(seconds: 90);
  static const double _minDistanceDeltaKm = 0.05;

  bool shouldPersist({
    required TripMeteringSnapshot snapshot,
    required DateTime now,
    required TripMeteringSnapshot? lastPersistedSnapshot,
    required DateTime? lastPersistedAt,
    required bool forcePersist,
  }) {
    if (forcePersist) {
      return true;
    }
    if (lastPersistedSnapshot == null || lastPersistedAt == null) {
      return true;
    }
    final elapsed = now.difference(lastPersistedAt);
    if (elapsed < _minWriteInterval) {
      return false;
    }
    final changedMinutes =
        snapshot.totalMinutes != lastPersistedSnapshot.totalMinutes;
    final changedWait =
        snapshot.totalWaitMinutes != lastPersistedSnapshot.totalWaitMinutes;
    final changedEstimate =
        snapshot.estimatedCostMinor != lastPersistedSnapshot.estimatedCostMinor;
    final changedMultiplier =
        snapshot.activeMultiplierId != lastPersistedSnapshot.activeMultiplierId;
    final distanceDelta =
        (snapshot.totalDistanceKm - lastPersistedSnapshot.totalDistanceKm)
            .abs();
    final changedDistanceEnough = distanceDelta >= _minDistanceDeltaKm;
    return changedMinutes ||
        changedWait ||
        changedEstimate ||
        changedMultiplier ||
        changedDistanceEnough;
  }
}
