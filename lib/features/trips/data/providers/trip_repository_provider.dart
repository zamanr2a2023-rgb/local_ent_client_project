import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/data/firebase/providers/firestore_service_provider.dart';
import '../../../../core/data/firebase/providers/functions_service_provider.dart';
import '../../../../core/data/network/providers/queued_write_executor_provider.dart';
import '../../domain/repositories/trip_repository.dart';
import '../mappers/trip_firestore_mapper.dart';
import '../repositories/trip_repository_impl.dart';

final tripRepositoryImplementationProvider = Provider<TripRepository>((ref) {
  return TripRepositoryImpl(
    ref.watch(firestoreServiceProvider),
    const TripFirestoreMapper(),
    ref.watch(functionsServiceProvider),
    ref.watch(queuedWriteExecutorProvider),
  );
});
