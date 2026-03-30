import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../trips/application/providers/reservation_domain_providers.dart';
import '../../../trips/domain/entities/reservation.dart';

final operationalReservationsProvider = StreamProvider<List<Reservation>>((
  ref,
) {
  return ref.watch(watchUpcomingOperationalReservationsProvider)();
});
