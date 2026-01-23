import '../entities/driver_status.dart';
import '../repositories/driver_status_store.dart';

class SaveDriverStatusForDriver {
  const SaveDriverStatusForDriver(this._store);

  final DriverStatusStore _store;

  Future<void> call(String driverId, DriverStatus status) {
    return _store.saveStatus(driverId, status);
  }
}
