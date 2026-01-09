import 'dart:developer';

import '../entities/trip.dart';
import '../repositories/trips_repository.dart';

class RespondTripExtensionUseCase {
  RespondTripExtensionUseCase(this._repository);

  final TripsRepository _repository;

  Future<Trip> execute(RespondTripExtensionRequest request) async {
    log(
      'Trip extension response started tripId=${request.tripId} accepted=${request.accepted}.',
      name: 'RespondTripExtensionUseCase',
    );
    try {
      final trip = await _repository.respondToExtension(
        tripId: request.tripId,
        accepted: request.accepted,
      );
      log('Trip extension response completed tripId=${trip.id}.',
          name: 'RespondTripExtensionUseCase');
      return trip;
    } catch (error, stackTrace) {
      log(
        'Trip extension response failed tripId=${request.tripId}.',
        name: 'RespondTripExtensionUseCase',
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }
}

class RespondTripExtensionRequest {
  const RespondTripExtensionRequest({
    required this.tripId,
    required this.accepted,
  });

  final String tripId;
  final bool accepted;
}
