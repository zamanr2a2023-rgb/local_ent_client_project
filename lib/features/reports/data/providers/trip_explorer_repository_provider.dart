import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/data/firebase/providers/firestore_service_provider.dart';
import '../../domain/repositories/trip_explorer_repository.dart';
import '../repositories/trip_explorer_repository_impl.dart';

final tripExplorerRepositoryImplementationProvider =
    Provider<TripExplorerRepository>((ref) {
      return TripExplorerRepositoryImpl(ref.watch(firestoreServiceProvider));
    });
