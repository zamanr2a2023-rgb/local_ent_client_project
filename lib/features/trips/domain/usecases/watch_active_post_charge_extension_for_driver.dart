import '../entities/trip.dart';
import '../repositories/trip_repository.dart';

class WatchActivePostChargeExtensionForDriver {
  const WatchActivePostChargeExtensionForDriver(this._repository);

  final TripRepository _repository;

  Stream<Trip?> call(String driverId) {
    return _repository.watchActivePostChargeExtensionForDriver(driverId);
  }
}
