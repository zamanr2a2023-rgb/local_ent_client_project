import '../entities/trip.dart';
import '../repositories/trip_repository.dart';

class WatchTripById {
  const WatchTripById(this._repository);

  final TripRepository _repository;

  Stream<Trip?> call(String tripId) {
    return _repository.watchTripById(tripId);
  }
}
