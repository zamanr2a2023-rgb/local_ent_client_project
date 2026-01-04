import 'dart:developer';

import '../entities/reservation.dart';
import '../repositories/reservations_repository.dart';
import '../../../trips/domain/entities/geo_point.dart';

class CreateReservationUseCase {
  CreateReservationUseCase(this._repository);

  final ReservationsRepository _repository;

  Future<Reservation> execute(CreateReservationRequest request) async {
    log(
      'Reservation creation started for clientId=${request.clientId}.',
      name: 'CreateReservationUseCase',
    );
    try {
      final reservation = await _repository.createReservation(
        clientId: request.clientId,
        scheduledAt: request.scheduledAt,
        pickup: request.pickup,
        destination: request.destination,
        notes: request.notes,
      );
      log(
        'Reservation created with id=${reservation.id}.',
        name: 'CreateReservationUseCase',
      );
      return reservation;
    } catch (error, stackTrace) {
      log(
        'Reservation creation failed for clientId=${request.clientId}.',
        name: 'CreateReservationUseCase',
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }
}

class CreateReservationRequest {
  const CreateReservationRequest({
    required this.clientId,
    required this.scheduledAt,
    required this.pickup,
    required this.destination,
    this.notes,
  });

  final String clientId;
  final DateTime scheduledAt;
  final GeoPoint pickup;
  final GeoPoint destination;
  final String? notes;
}
