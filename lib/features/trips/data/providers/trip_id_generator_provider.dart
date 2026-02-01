import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/data/firebase/providers/firestore_service_provider.dart';
import '../../domain/services/trip_id_generator.dart';
import '../services/trip_id_generator_impl.dart';

final tripIdGeneratorImplementationProvider = Provider<TripIdGenerator>((ref) {
  return TripIdGeneratorImpl(ref.watch(firestoreServiceProvider));
});
