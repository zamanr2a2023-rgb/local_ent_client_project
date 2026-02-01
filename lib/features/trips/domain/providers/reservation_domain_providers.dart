import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/time/providers/clock_provider.dart';
import '../repositories/reservation_repository.dart';
import '../services/reservation_id_generator.dart';
import '../services/reservation_policy.dart';
import '../usecases/build_reservation_overview.dart';
import '../usecases/cancel_reservation.dart';
import '../usecases/create_reservation.dart';
import '../usecases/get_client_reservations.dart';
import '../usecases/get_driver_daily_reservations.dart';
import '../usecases/update_reservation.dart';

final reservationRepositoryProvider = Provider<ReservationRepository>((ref) {
  throw UnimplementedError('ReservationRepository deve ser fornecido.');
});

final reservationIdGeneratorProvider = Provider<ReservationIdGenerator>((ref) {
  throw UnimplementedError('ReservationIdGenerator deve ser fornecido.');
});

final reservationPolicyProvider = Provider<ReservationPolicy>((ref) {
  return const ReservationPolicy();
});

final getClientReservationsProvider = Provider<GetClientReservations>((ref) {
  return GetClientReservations(ref.watch(reservationRepositoryProvider));
});

final getDriverDailyReservationsProvider =
    Provider<GetDriverDailyReservations>((ref) {
  return GetDriverDailyReservations(ref.watch(reservationRepositoryProvider));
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

final buildReservationOverviewProvider =
    Provider<BuildReservationOverview>((ref) {
  return BuildReservationOverview(
    ref.watch(reservationPolicyProvider),
    ref.watch(clockProvider),
  );
});
