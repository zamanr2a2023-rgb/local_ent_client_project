import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/data/firebase/providers/firestore_service_provider.dart';
import '../../domain/repositories/driver_heartbeat_store.dart';
import '../repositories/driver_heartbeat_store_impl.dart';

final driverHeartbeatStoreImplementationProvider =
    Provider<DriverHeartbeatStore>((ref) {
      return DriverHeartbeatStoreImpl(ref.watch(firestoreServiceProvider));
    });
