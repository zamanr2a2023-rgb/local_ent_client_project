import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/data/firebase/providers/firebase_storage_service_provider.dart';
import '../../../../core/data/firebase/providers/firestore_service_provider.dart';
import '../../../../core/data/media/providers/image_compression_service_provider.dart';
import '../../domain/repositories/vehicle_repository.dart';
import '../mappers/vehicle_firestore_mapper.dart';
import '../repositories/vehicle_repository_impl.dart';

final vehicleRepositoryImplementationProvider = Provider<VehicleRepository>((
  ref,
) {
  return VehicleRepositoryImpl(
    ref.watch(firestoreServiceProvider),
    ref.watch(firebaseStorageServiceProvider),
    ref.watch(imageCompressionServiceProvider),
    const VehicleFirestoreMapper(),
  );
});
