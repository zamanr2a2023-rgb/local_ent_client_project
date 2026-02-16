import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/data/firebase/providers/firestore_service_provider.dart';
import '../../domain/repositories/trip_driver_contact_repository.dart';
import '../mappers/trip_driver_contact_snapshot_firestore_mapper.dart';
import '../repositories/trip_driver_contact_repository_impl.dart';

final tripDriverContactRepositoryImplementationProvider =
    Provider<TripDriverContactRepository>((ref) {
      return TripDriverContactRepositoryImpl(
        ref.watch(firestoreServiceProvider),
        const TripDriverContactSnapshotFirestoreMapper(),
      );
    });
