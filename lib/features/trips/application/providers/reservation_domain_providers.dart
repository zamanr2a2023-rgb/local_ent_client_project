import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/time/providers/clock_provider.dart';
import '../../domain/repositories/reservation_repository.dart';
import '../../domain/services/reservation_id_generator.dart';
import '../../domain/services/reservation_policy.dart';
import '../../domain/usecases/build_reservation_overview.dart';
import '../../domain/usecases/cancel_reservation.dart';
import '../../domain/usecases/cancel_recurring_reservation_series.dart';
import '../../domain/usecases/create_reservation.dart';
import '../../domain/usecases/create_recurring_reservation_series.dart';
import '../../domain/usecases/get_client_reservations.dart';
import '../../domain/usecases/get_driver_daily_reservations.dart';
import '../../domain/usecases/update_recurring_reservation_series.dart';
import '../../domain/usecases/update_reservation.dart';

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

final getDriverDailyReservationsProvider = Provider<GetDriverDailyReservations>(
  (ref) {
    return GetDriverDailyReservations(ref.watch(reservationRepositoryProvider));
  },
);

final createReservationProvider = Provider<CreateReservation>((ref) {
  return CreateReservation(
    ref.watch(reservationRepositoryProvider),
    ref.watch(reservationIdGeneratorProvider),
  );
});

final updateReservationProvider = Provider<UpdateReservation>((ref) {
  return UpdateReservation(ref.watch(reservationRepositoryProvider));
});

final createRecurringReservationSeriesProvider =
    Provider<CreateRecurringReservationSeries>((ref) {
      return CreateRecurringReservationSeries(
        ref.watch(reservationRepositoryProvider),
      );
    });

final updateRecurringReservationSeriesProvider =
    Provider<UpdateRecurringReservationSeries>((ref) {
      return UpdateRecurringReservationSeries(
        ref.watch(reservationRepositoryProvider),
      );
    });

final cancelRecurringReservationSeriesProvider =
    Provider<CancelRecurringReservationSeries>((ref) {
      return CancelRecurringReservationSeries(
        ref.watch(reservationRepositoryProvider),
      );
    });

final cancelReservationProvider = Provider<CancelReservation>((ref) {
  return CancelReservation(ref.watch(reservationRepositoryProvider));
});

final buildReservationOverviewProvider = Provider<BuildReservationOverview>((
  ref,
) {
  return BuildReservationOverview(
    ref.watch(reservationPolicyProvider),
    ref.watch(clockProvider),
  );
});
