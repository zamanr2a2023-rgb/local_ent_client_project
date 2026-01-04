import 'dart:developer';

import '../entities/trip.dart';
import '../repositories/trips_repository.dart';

class AssignDriverUseCase {
  AssignDriverUseCase(this._repository);

  final TripsRepository _repository;

  Future<Trip> execute(String tripId) async {
    log('Driver assignment started for tripId=$tripId.',
        name: 'AssignDriverUseCase');
    try {
      final trip = await _repository.assignDriver(tripId: tripId);
      log(
        'Driver assignment completed for tripId=$tripId.',
        name: 'AssignDriverUseCase',
      );
      return trip;
    } catch (error, stackTrace) {
      log(
        'Driver assignment failed for tripId=$tripId.',
        name: 'AssignDriverUseCase',
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }
}
