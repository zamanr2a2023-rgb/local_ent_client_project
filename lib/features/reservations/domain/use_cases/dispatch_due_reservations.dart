import 'dart:developer';

import '../entities/reservation.dart';
import '../repositories/reservations_repository.dart';

class DispatchDueReservationsUseCase {
  DispatchDueReservationsUseCase(this._repository);

  final ReservationsRepository _repository;

  Future<List<Reservation>> execute(DateTime now) async {
    log(
      'Dispatching due reservations for now=$now.',
      name: 'DispatchDueReservationsUseCase',
    );
    try {
      final reservations = await _repository.dispatchDueReservations(now: now);
      log(
        'Dispatched ${reservations.length} due reservations.',
        name: 'DispatchDueReservationsUseCase',
      );
      return reservations;
    } catch (error, stackTrace) {
      log(
        'Dispatch due reservations failed for now=$now.',
        name: 'DispatchDueReservationsUseCase',
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }
}
