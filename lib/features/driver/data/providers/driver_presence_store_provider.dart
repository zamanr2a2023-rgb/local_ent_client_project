import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/data/firebase/providers/realtime_db_service_provider.dart';
import '../../domain/repositories/driver_presence_store.dart';
import '../repositories/driver_presence_store_impl.dart';

final driverPresenceStoreImplementationProvider = Provider<DriverPresenceStore>(
  (ref) {
    return DriverPresenceStoreImpl(ref.watch(realtimeDbServiceProvider));
  },
);
