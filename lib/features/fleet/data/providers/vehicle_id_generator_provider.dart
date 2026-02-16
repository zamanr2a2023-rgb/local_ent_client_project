import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/data/firebase/providers/firestore_service_provider.dart';
import '../../domain/services/vehicle_id_generator.dart';
import '../services/vehicle_id_generator_impl.dart';

final vehicleIdGeneratorImplementationProvider = Provider<VehicleIdGenerator>((
  ref,
) {
  return VehicleIdGeneratorImpl(ref.watch(firestoreServiceProvider));
});
