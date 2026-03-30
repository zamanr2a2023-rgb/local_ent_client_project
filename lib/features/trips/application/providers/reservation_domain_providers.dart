import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/repositories/reservation_repository.dart';
import '../../domain/services/reservation_id_generator.dart';
import '../../domain/services/reservation_policy.dart';
import '../../domain/usecases/cancel_reservation.dart';
import '../../domain/usecases/create_reservation.dart';
import '../../domain/usecases/get_driver_daily_reservations.dart';
import '../../domain/usecases/update_reservation.dart';
import '../../domain/usecases/watch_upcoming_operational_reservations.dart';

final reservationRepositoryProvider = Provider<ReservationRepository>((ref) {
  throw UnimplementedError('ReservationRepository deve ser fornecido.');
});

final reservationIdGeneratorProvider = Provider<ReservationIdGenerator>((ref) {
  throw UnimplementedError('ReservationIdGenerator deve ser fornecido.');
});

final reservationPolicyProvider = Provider<ReservationPolicy>((ref) {
  return const ReservationPolicy();
});

final getDriverDailyReservationsProvider = Provider<GetDriverDailyReservations>(
  (ref) {
    return GetDriverDailyReservations(ref.watch(reservationRepositoryProvider));
  },
);

final watchUpcomingOperationalReservationsProvider =
    Provider<WatchUpcomingOperationalReservations>((ref) {
      return WatchUpcomingOperationalReservations(
        ref.watch(reservationRepositoryProvider),
      );
    });

final createReservationProvider = Provider<CreateReservation>((ref) {
  return CreateReservation(
    ref.watch(reservationRepositoryProvider),
    ref.watch(reservationIdGeneratorProvider),
  );
});

final updateReservationProvider = Provider<UpdateReservation>((ref) {
  return UpdateReservation(ref.watch(reservationRepositoryProvider));
});

final cancelReservationProvider = Provider<CancelReservation>((ref) {
  return CancelReservation(ref.watch(reservationRepositoryProvider));
});
