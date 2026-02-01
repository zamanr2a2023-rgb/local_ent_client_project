import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/data/firebase/providers/firestore_service_provider.dart';
import '../../domain/repositories/driver_status_store.dart';
import '../mappers/driver_status_firestore_mapper.dart';
import '../repositories/driver_status_store_impl.dart';

final driverStatusStoreImplementationProvider = Provider<DriverStatusStore>((
  ref,
) {
  return DriverStatusStoreImpl(
    ref.watch(firestoreServiceProvider),
    const DriverStatusFirestoreMapper(),
  );
});
