import 'dart:developer';

import '../entities/geo_point.dart';
import '../entities/trip.dart';
import '../repositories/trips_repository.dart';
import '../../../billing/domain/use_cases/can_client_request_trip.dart';

class CreateImmediateTripRequestUseCase {
  CreateImmediateTripRequestUseCase(
    this._repository,
    this._canClientRequestTripUseCase,
  );

  final TripsRepository _repository;
  final CanClientRequestTripUseCase _canClientRequestTripUseCase;

  Future<Trip> execute(CreateImmediateTripRequest request) async {
    log(
      'Immediate trip request started for clientId=${request.clientId}.',
      name: 'CreateImmediateTripRequestUseCase',
    );
    try {
      final canRequest =
          await _canClientRequestTripUseCase.execute(request.clientId);
      if (!canRequest) {
        log(
          'Immediate trip request blocked for clientId=${request.clientId}.',
          name: 'CreateImmediateTripRequestUseCase',
        );
        throw const TripRequestBlockedException();
      }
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

class TripRequestBlockedException implements Exception {
  const TripRequestBlockedException();
}
