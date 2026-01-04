import 'dart:developer';

import '../entities/geo_point.dart';
import '../entities/trip.dart';
import '../repositories/trips_repository.dart';

class CreateImmediateTripRequestUseCase {
  CreateImmediateTripRequestUseCase(this._repository);

  final TripsRepository _repository;

  Future<Trip> execute(CreateImmediateTripRequest request) async {
    log(
      'Immediate trip request started for clientId=${request.clientId}.',
      name: 'CreateImmediateTripRequestUseCase',
    );
    try {
      final trip = await _repository.createImmediateTripRequest(
        clientId: request.clientId,
        pickup: request.pickup,
        destination: request.destination,
      );
      log(
        'Immediate trip request created for tripId=${trip.id}.',
        name: 'CreateImmediateTripRequestUseCase',
      );
      return trip;
    } catch (error, stackTrace) {
      log(
        'Immediate trip request failed for clientId=${request.clientId}.',
        name: 'CreateImmediateTripRequestUseCase',
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }
}

class CreateImmediateTripRequest {
  const CreateImmediateTripRequest({
    required this.clientId,
    required this.pickup,
    required this.destination,
  });

  final String clientId;
  final GeoPoint pickup;
  final GeoPoint destination;
}
