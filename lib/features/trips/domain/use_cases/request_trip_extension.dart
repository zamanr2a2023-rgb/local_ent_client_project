import 'dart:developer';

import '../entities/trip.dart';
import '../repositories/trips_repository.dart';

class RequestTripExtensionUseCase {
  RequestTripExtensionUseCase(this._repository);

  final TripsRepository _repository;

  Future<Trip> execute(String tripId) async {
    log('Trip extension request started tripId=$tripId.',
        name: 'RequestTripExtensionUseCase');
    try {
      final trip = await _repository.requestExtension(tripId: tripId);
      log('Trip extension requested tripId=${trip.id}.',
          name: 'RequestTripExtensionUseCase');
      return trip;
    } catch (error, stackTrace) {
      log(
        'Trip extension request failed tripId=$tripId.',
        name: 'RequestTripExtensionUseCase',
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }
}
