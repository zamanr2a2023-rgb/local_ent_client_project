import 'dart:developer';

import '../entities/trip.dart';
import '../repositories/trips_repository.dart';

class UpdateTripStatusUseCase {
  UpdateTripStatusUseCase(this._repository);

  final TripsRepository _repository;

  Future<void> execute(String tripId, TripStatus status) {
    log(
      'Updating tripId=$tripId to status=${status.name}.',
      name: 'UpdateTripStatusUseCase',
    );
    return _repository.updateTripStatus(tripId, status);
  }
}
