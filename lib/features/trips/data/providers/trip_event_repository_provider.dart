import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/data/firebase/providers/firestore_service_provider.dart';
import '../../../../core/data/network/providers/queued_write_executor_provider.dart';
import '../../domain/repositories/trip_event_repository.dart';
import '../mappers/trip_event_firestore_mapper.dart';
import '../repositories/trip_event_repository_impl.dart';

final tripEventRepositoryImplementationProvider = Provider<TripEventRepository>(
  (ref) {
    return TripEventRepositoryImpl(
      ref.watch(firestoreServiceProvider),
      const TripEventFirestoreMapper(),
      ref.watch(queuedWriteExecutorProvider),
    );
  },
);
