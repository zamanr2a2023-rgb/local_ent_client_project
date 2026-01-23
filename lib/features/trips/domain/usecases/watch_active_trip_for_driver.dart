import '../entities/trip.dart';
import '../repositories/trip_repository.dart';

class WatchActiveTripForDriver {
  const WatchActiveTripForDriver(this._repository);

  final TripRepository _repository;

  Stream<Trip?> call(String driverId) {
    return _repository.watchActiveTripForDriver(driverId);
  }
}
