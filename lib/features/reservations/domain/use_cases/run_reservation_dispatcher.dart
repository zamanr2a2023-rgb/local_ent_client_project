import 'dart:developer';

import '../../../../core/time/clock.dart';
import '../../../trips/domain/entities/trip.dart';
import '../../../trips/domain/repositories/trips_repository.dart';
import '../entities/reservation.dart';
import '../repositories/reservations_repository.dart';

class RunReservationDispatcherUseCase {
  RunReservationDispatcherUseCase(
    this._reservationsRepository,
    this._tripsRepository,
    this._clock,
  );

  final ReservationsRepository _reservationsRepository;
  final TripsRepository _tripsRepository;
  final Clock _clock;

  Future<List<Reservation>> execute() async {
    final now = _clock.now();
    log(
      'Running reservation dispatcher for now=$now.',
      name: 'RunReservationDispatcherUseCase',
    );
    final dueReservations =
        await _reservationsRepository.dispatchDueReservations(now: now);
    final dispatchedReservations = <Reservation>[];

    for (final reservation in dueReservations) {
      if (!_isDispatchable(reservation, now)) {
        continue;
      }
      final result = await _dispatchReservation(reservation);
      if (result != null) {
        dispatchedReservations.add(result);
      }
    }

    return dispatchedReservations;
  }

  bool _isDispatchable(Reservation reservation, DateTime now) {
    if (reservation.status != ReservationStatus.scheduled) {
      return false;
    }
    if (reservation.scheduledAt.isAfter(now)) {
      return false;
    }
    final dispatchStart = DateTime(
      reservation.scheduledAt.year,
      reservation.scheduledAt.month,
      reservation.scheduledAt.day,
      5,
    );
    return !now.isBefore(dispatchStart);
  }

  Future<Reservation?> _dispatchReservation(Reservation reservation) async {
    try {
      final trip = await _tripsRepository.createImmediateTripRequest(
        clientId: reservation.riderId,
        pickup: reservation.pickup,
        destination: reservation.dropoff,
      );
      return _assignDriver(reservation, trip);
    } catch (error, stackTrace) {
      log(
        'Reservation dispatch failed for reservationId=${reservation.id}.',
        name: 'RunReservationDispatcherUseCase',
        error: error,
        stackTrace: stackTrace,
      );
      final failed = reservation.copyWith(status: ReservationStatus.failed);
      await _reservationsRepository.updateReservation(failed);
      return failed;
    }
  }

  Future<Reservation> _assignDriver(Reservation reservation, Trip trip) async {
    try {
      await _tripsRepository.assignDriver(tripId: trip.id);
      final dispatched = reservation.copyWith(
        status: ReservationStatus.dispatched,
        tripId: trip.id,
      );
      await _reservationsRepository.updateReservation(dispatched);
      return dispatched;
    } catch (error, stackTrace) {
      log(
        'Reservation assignment failed for reservationId=${reservation.id}.',
        name: 'RunReservationDispatcherUseCase',
        error: error,
        stackTrace: stackTrace,
      );
      final failed = reservation.copyWith(
        status: ReservationStatus.failed,
        tripId: trip.id,
      );
      await _reservationsRepository.updateReservation(failed);
      return failed;
    }
  }
}
