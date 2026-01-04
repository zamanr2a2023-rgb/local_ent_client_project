import 'dart:developer';

import '../entities/trip.dart';
import '../entities/trip_status.dart';
import '../repositories/trips_repository.dart';

class UpdateTripStatusUseCase {
  UpdateTripStatusUseCase(this._repository);

  final TripsRepository _repository;

  Future<Trip> execute(UpdateTripStatusRequest request) async {
    log(
      'Trip status update started for tripId=${request.tripId}, nextStatus=${request.nextStatus.name}.',
      name: 'UpdateTripStatusUseCase',
    );
    try {
      final trip = await _repository.updateTripStatus(
        tripId: request.tripId,
        nextStatus: request.nextStatus,
      );
      log(
        'Trip status updated for tripId=${trip.id}, status=${trip.status.name}.',
        name: 'UpdateTripStatusUseCase',
      );
      return trip;
    } catch (error, stackTrace) {
      log(
        'Trip status update failed for tripId=${request.tripId}.',
        name: 'UpdateTripStatusUseCase',
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }
}

class UpdateTripStatusRequest {
  const UpdateTripStatusRequest({
    required this.tripId,
    required this.nextStatus,
  });

  final String tripId;
  final TripStatus nextStatus;
}
