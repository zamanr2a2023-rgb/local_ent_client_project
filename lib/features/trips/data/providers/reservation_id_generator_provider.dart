import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/data/firebase/providers/firestore_service_provider.dart';
import '../../domain/services/reservation_id_generator.dart';
import '../services/reservation_id_generator_impl.dart';

final reservationIdGeneratorImplementationProvider =
    Provider<ReservationIdGenerator>((ref) {
      return ReservationIdGeneratorImpl(ref.watch(firestoreServiceProvider));
    });
