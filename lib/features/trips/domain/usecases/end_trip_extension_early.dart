import '../repositories/trip_repository.dart';

class EndTripExtensionEarly {
  const EndTripExtensionEarly(this._repository);

  final TripRepository _repository;

  Future<void> call({required String tripId}) {
    return _repository.endTripExtensionEarly(tripId: tripId);
  }
}
