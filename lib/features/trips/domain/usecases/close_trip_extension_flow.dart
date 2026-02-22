import '../repositories/trip_repository.dart';

class CloseTripExtensionFlow {
  const CloseTripExtensionFlow(this._repository);

  final TripRepository _repository;

  Future<void> call({required String tripId}) {
    return _repository.closeTripExtensionFlow(tripId: tripId);
  }
}
