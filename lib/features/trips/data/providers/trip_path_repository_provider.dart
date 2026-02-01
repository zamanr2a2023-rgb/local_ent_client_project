import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/data/firebase/providers/firestore_service_provider.dart';
import '../../domain/repositories/trip_path_repository.dart';
import '../mappers/trip_path_point_firestore_mapper.dart';
import '../repositories/trip_path_repository_impl.dart';

final tripPathRepositoryImplementationProvider = Provider<TripPathRepository>((
  ref,
) {
  return TripPathRepositoryImpl(
    ref.watch(firestoreServiceProvider),
    const TripPathPointFirestoreMapper(),
  );
});
