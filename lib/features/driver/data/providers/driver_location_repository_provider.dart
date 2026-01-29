import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/data/firebase/providers/firestore_service_provider.dart';
import '../../domain/repositories/driver_location_repository.dart';
import '../mappers/driver_location_firestore_mapper.dart';
import '../repositories/driver_location_repository_impl.dart';

final driverLocationRepositoryImplementationProvider =
    Provider<DriverLocationRepository>((ref) {
  return DriverLocationRepositoryImpl(
    ref.watch(firestoreServiceProvider),
    const DriverLocationFirestoreMapper(),
  );
});
