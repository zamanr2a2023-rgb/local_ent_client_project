import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/repositories/driver_repository.dart';
import '../../domain/repositories/driver_device_location_repository.dart';
import '../../domain/repositories/driver_heartbeat_store.dart';
import '../../domain/repositories/driver_location_repository.dart';
import '../../domain/repositories/driver_presence_store.dart';
import '../../domain/repositories/driver_status_store.dart';
import '../../domain/services/driver_location_sharing_coordinator.dart';
import '../../domain/services/driver_marker_heading_calculator.dart';
import '../../domain/services/driver_tracking_permission_service.dart';
import '../../domain/usecases/driver_location_streamer.dart';
import '../../domain/usecases/get_driver_status.dart';
import '../../domain/usecases/get_driver_status_for_driver.dart';
import '../../domain/usecases/is_background_tracking_trip_state.dart';
import '../../domain/usecases/save_driver_status_for_driver.dart';
import '../../domain/usecases/should_share_driver_location.dart';
import '../../domain/usecases/watch_driver_location.dart';
import '../../domain/usecases/cleanup_driver_session.dart';

final driverRepositoryProvider = Provider<DriverRepository>((ref) {
  throw UnimplementedError('DriverRepository deve ser fornecido.');
});

final driverLocationRepositoryProvider = Provider<DriverLocationRepository>((
  ref,
) {
  throw UnimplementedError('DriverLocationRepository deve ser fornecido.');
});

final driverHeartbeatStoreProvider = Provider<DriverHeartbeatStore>((ref) {
  throw UnimplementedError('DriverHeartbeatStore deve ser fornecido.');
});

final driverDeviceLocationRepositoryProvider =
    Provider<DriverDeviceLocationRepository>((ref) {
      throw UnimplementedError(
        'DriverDeviceLocationRepository deve ser fornecido.',
      );
    });

final driverStatusStoreProvider = Provider<DriverStatusStore>((ref) {
  throw UnimplementedError('DriverStatusStore deve ser fornecido.');
});

final driverTrackingPermissionServiceProvider =
    Provider<DriverTrackingPermissionService>((ref) {
      throw UnimplementedError(
        'DriverTrackingPermissionService deve ser fornecido.',
      );
    });

final driverPresenceStoreProvider = Provider<DriverPresenceStore>((ref) {
  throw UnimplementedError('DriverPresenceStore deve ser fornecido.');
});

final getDriverStatusProvider = Provider<GetDriverStatus>((ref) {
  return GetDriverStatus(ref.watch(driverRepositoryProvider));
});

final getDriverStatusForDriverProvider = Provider<GetDriverStatusForDriver>((
  ref,
) {
  return GetDriverStatusForDriver(ref.watch(driverStatusStoreProvider));
});

final saveDriverStatusForDriverProvider = Provider<SaveDriverStatusForDriver>((
  ref,
) {
  return SaveDriverStatusForDriver(
    ref.watch(driverStatusStoreProvider),
    ref.watch(driverPresenceStoreProvider),
  );
});

final driverLocationStreamerProvider = Provider<DriverLocationStreamer>((ref) {
  final streamer = DriverLocationStreamer(
    ref.watch(driverDeviceLocationRepositoryProvider),
    ref.watch(driverLocationRepositoryProvider),
    ref.watch(driverHeartbeatStoreProvider),
    ref.watch(driverPresenceStoreProvider),
  );
  ref.onDispose(() => unawaited(streamer.dispose()));
  return streamer;
});

final isBackgroundTrackingTripStateProvider =
    Provider<IsBackgroundTrackingTripState>((ref) {
      return const IsBackgroundTrackingTripState();
    });

final shouldShareDriverLocationProvider = Provider<ShouldShareDriverLocation>((
  ref,
) {
  return ShouldShareDriverLocation(
    ref.watch(isBackgroundTrackingTripStateProvider),
  );
});

final driverLocationSharingCoordinatorProvider =
    Provider<DriverLocationSharingCoordinator>((ref) {
      final coordinator = DriverLocationSharingCoordinator(
        streamer: ref.watch(driverLocationStreamerProvider),
        shouldShareDriverLocation: ref.watch(shouldShareDriverLocationProvider),
        presenceStore: ref.watch(driverPresenceStoreProvider),
        isBackgroundTrackingTripState: ref.watch(
          isBackgroundTrackingTripStateProvider,
        ),
        saveDriverStatusForDriver: ref.watch(saveDriverStatusForDriverProvider),
      );
      ref.onDispose(() => unawaited(coordinator.dispose()));
      return coordinator;
    });

final driverMarkerHeadingCalculatorProvider =
    Provider<DriverMarkerHeadingCalculator>((ref) {
      // The car asset points east (right) at zero rotation, but heading is
      // compass-based (0° = north), so we calibrate marker rotation once here.
      return const DriverMarkerHeadingCalculator(
        assetHeadingOffsetDegrees: -90,
      );
    });

final watchDriverLocationProvider = Provider<WatchDriverLocation>((ref) {
  return WatchDriverLocation(ref.watch(driverLocationRepositoryProvider));
});

final cleanupDriverSessionProvider = Provider<CleanupDriverSession>((ref) {
  return CleanupDriverSession(
    statusStore: ref.watch(driverStatusStoreProvider),
    locationRepository: ref.watch(driverLocationRepositoryProvider),
    locationSharingCoordinator: ref.watch(
      driverLocationSharingCoordinatorProvider,
    ),
  );
});
