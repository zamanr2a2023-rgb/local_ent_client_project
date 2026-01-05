import 'dart:developer';

import '../../domain/entities/reservation.dart';
import '../../domain/repositories/reservations_repository.dart';
import '../../../shared/data/mock_data_store.dart';
import '../../../trips/domain/entities/geo_point.dart';

class MockReservationsRepository implements ReservationsRepository {
  MockReservationsRepository(this._store);

  final MockDataStore _store;

  @override
  Future<Reservation> createReservation({
    required String clientId,
    required DateTime scheduledAt,
    required GeoPoint pickup,
    required GeoPoint destination,
    String? notes,
  }) async {
    log(
      'Creating reservation for clientId=$clientId scheduledAt=$scheduledAt.',
      name: 'MockReservationsRepository',
    );
    return _store.createReservation(
      riderId: clientId,
      scheduledAt: scheduledAt,
      pickup: pickup,
      dropoff: destination,
      notes: notes,
    );
  }

  @override
  Future<List<Reservation>> dispatchDueReservations({
    required DateTime now,
  }) async {
    log(
      'Dispatching due reservations at $now.',
      name: 'MockReservationsRepository',
    );
    return _store.dispatchDueReservations(now);
  }

  @override
  Future<List<Reservation>> fetchReservations({
    required String clientId,
  }) async {
    log(
      'Fetching reservations for clientId=$clientId.',
      name: 'MockReservationsRepository',
    );
    return _store.fetchReservations(clientId);
  }
}
