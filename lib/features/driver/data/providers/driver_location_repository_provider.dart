import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/data/firebase/providers/realtime_db_service_provider.dart';
import '../../domain/repositories/driver_location_repository.dart';
import '../mappers/driver_location_realtime_db_mapper.dart';
import '../repositories/driver_location_repository_impl.dart';

final driverLocationRepositoryImplementationProvider =
    Provider<DriverLocationRepository>((ref) {
      return DriverLocationRepositoryImpl(
        ref.watch(realtimeDbServiceProvider),
        const DriverLocationRealtimeDbMapper(),
      );
    });
