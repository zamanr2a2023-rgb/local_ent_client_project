import '../entities/trip.dart';
import '../repositories/trip_repository.dart';

class WatchActivePostChargeExtensionForClient {
  const WatchActivePostChargeExtensionForClient(this._repository);

  final TripRepository _repository;

  Stream<Trip?> call(String clientId) {
    return _repository.watchActivePostChargeExtensionForClient(clientId);
  }
}
