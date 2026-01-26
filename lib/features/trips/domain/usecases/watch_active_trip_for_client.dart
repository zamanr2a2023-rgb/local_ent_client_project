import '../entities/trip.dart';
import '../repositories/trip_repository.dart';

class WatchActiveTripForClient {
  const WatchActiveTripForClient(this._repository);

  final TripRepository _repository;

  Stream<Trip?> call(String clientId) {
    return _repository.watchActiveTripForClient(clientId);
  }
}
