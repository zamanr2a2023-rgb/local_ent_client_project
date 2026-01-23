import '../entities/driver_status.dart';
import '../repositories/driver_status_store.dart';

class GetDriverStatusForDriver {
  const GetDriverStatusForDriver(this._store);

  final DriverStatusStore _store;

  Future<DriverStatus?> call(String driverId) {
    return _store.fetchStatus(driverId);
  }
}
