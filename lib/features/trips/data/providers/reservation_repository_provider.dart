import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/data/firebase/providers/firestore_service_provider.dart';
import '../../../../core/data/firebase/providers/functions_service_provider.dart';
import '../../domain/repositories/reservation_repository.dart';
import '../mappers/reservation_firestore_mapper.dart';
import '../repositories/reservation_repository_impl.dart';

final reservationRepositoryImplementationProvider =
    Provider<ReservationRepository>((ref) {
      return ReservationRepositoryImpl(
        ref.watch(firestoreServiceProvider),
        ref.watch(functionsServiceProvider),
        const ReservationFirestoreMapper(),
      );
    });
