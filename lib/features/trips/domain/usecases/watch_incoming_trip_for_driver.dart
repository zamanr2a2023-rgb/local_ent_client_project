import '../entities/trip.dart';
import '../repositories/trip_repository.dart';

class WatchIncomingTripForDriver {
  const WatchIncomingTripForDriver(this._repository);

  final TripRepository _repository;

  Stream<Trip?> call(String driverId) {
    return _repository.watchAssignedTripForDriver(driverId);
  }
}
