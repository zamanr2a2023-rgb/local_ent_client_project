import 'dart:developer' as developer;

import '../../../../core/domain/entities/sort_order.dart';
import '../entities/reservation.dart';
import '../repositories/reservation_repository.dart';

class GetDriverDailyReservations {
  GetDriverDailyReservations(this._repository);

  final ReservationRepository _repository;

  Future<List<Reservation>> call({
    required String driverId,
    required DateTime date,
    SortOrder sortOrder = SortOrder.descending,
  }) async {
    final start = DateTime(date.year, date.month, date.day);
    final end = DateTime(date.year, date.month, date.day, 23, 59, 59, 999);
    developer.log(
      'A obter reservas diárias para motorista $driverId.',
      name: 'GetDriverDailyReservations',
    );
    final reservations = await _repository.fetchReservationsForDriver(
      driverId: driverId,
      start: start,
      end: end,
    );
    reservations.sort((a, b) {
      final comparison = a.scheduledAt.compareTo(b.scheduledAt);
      return sortOrder == SortOrder.ascending ? comparison : -comparison;
    });
    return reservations;
  }
}
