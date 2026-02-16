import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/data/firebase/providers/firestore_service_provider.dart';
import '../../../../core/data/firebase/providers/realtime_db_service_provider.dart';
import '../../domain/repositories/trip_assignment_repository.dart';
import '../../domain/services/trip_state_machine.dart';
import '../mappers/trip_event_firestore_mapper.dart';
import '../mappers/trip_firestore_mapper.dart';
import '../repositories/trip_assignment_repository_impl.dart';

final tripAssignmentRepositoryImplementationProvider =
    Provider<TripAssignmentRepository>((ref) {
      return TripAssignmentRepositoryImpl(
        ref.watch(firestoreServiceProvider),
        ref.watch(realtimeDbServiceProvider),
        const TripFirestoreMapper(),
        const TripEventFirestoreMapper(),
        const TripStateMachine(),
      );
    });
