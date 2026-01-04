import 'dart:developer';

import '../entities/driver_response.dart';
import '../entities/trip.dart';
import '../repositories/trips_repository.dart';

class DriverRespondToTripUseCase {
  DriverRespondToTripUseCase(this._repository);

  final TripsRepository _repository;

  Future<Trip> execute(DriverRespondToTripRequest request) async {
    log(
      'Driver response started for tripId=${request.tripId}, response=${request.response.name}.',
      name: 'DriverRespondToTripUseCase',
    );
    try {
      final trip = await _repository.driverRespond(
        tripId: request.tripId,
        response: request.response,
      );
      log(
        'Driver response recorded for tripId=${trip.id}.',
        name: 'DriverRespondToTripUseCase',
      );
      return trip;
    } catch (error, stackTrace) {
      log(
        'Driver response failed for tripId=${request.tripId}.',
        name: 'DriverRespondToTripUseCase',
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }
}

class DriverRespondToTripRequest {
  const DriverRespondToTripRequest({
    required this.tripId,
    required this.response,
  });

  final String tripId;
  final DriverResponse response;
}
