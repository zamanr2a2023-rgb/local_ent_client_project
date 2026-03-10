import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/logging/app_logger.dart';
import '../../../auth/application/providers/auth_domain_providers.dart';
import '../../../auth/domain/usecases/get_current_user_id.dart';
import '../../../trips/application/providers/trips_domain_providers.dart';
import '../../../trips/domain/entities/trip.dart';
import '../../../trips/domain/usecases/watch_active_trip_for_driver.dart';
import '../../application/providers/driver_domain_providers.dart';
import '../../domain/entities/driver_tracking_permission_status.dart';
import '../../domain/services/driver_location_sharing_coordinator.dart';
import '../../domain/services/driver_tracking_permission_service.dart';
import '../../domain/usecases/get_driver_status_for_driver.dart';
import '../../domain/usecases/is_background_tracking_trip_state.dart';
import '../../domain/usecases/should_share_driver_location.dart';

class DriverBackgroundTrackingRuntimeState {
  const DriverBackgroundTrackingRuntimeState({
    required this.isBackgroundTrackingArmed,
    required this.needsAlwaysPermission,
    required this.pendingStartOnResume,
    required this.pendingStopReconciliation,
    required this.permissionStatus,
    required this.hasOperationalTrip,
    required this.isPermissionActionInProgress,
  });

  final bool isBackgroundTrackingArmed;
  final bool needsAlwaysPermission;
  final bool pendingStartOnResume;
  final bool pendingStopReconciliation;
  final DriverTrackingPermissionStatus permissionStatus;
  final bool hasOperationalTrip;
  final bool isPermissionActionInProgress;

  bool get shouldShowPermissionGate {
    return hasOperationalTrip && needsAlwaysPermission;
  }

  bool get shouldOpenSettingsCta {
    return permissionStatus == DriverTrackingPermissionStatus.deniedForever ||
        permissionStatus == DriverTrackingPermissionStatus.serviceDisabled;
  }

  DriverBackgroundTrackingRuntimeState copyWith({
    bool? isBackgroundTrackingArmed,
    bool? needsAlwaysPermission,
    bool? pendingStartOnResume,
    bool? pendingStopReconciliation,
    DriverTrackingPermissionStatus? permissionStatus,
    bool? hasOperationalTrip,
    bool? isPermissionActionInProgress,
  }) {
    return DriverBackgroundTrackingRuntimeState(
      isBackgroundTrackingArmed:
          isBackgroundTrackingArmed ?? this.isBackgroundTrackingArmed,
      needsAlwaysPermission:
          needsAlwaysPermission ?? this.needsAlwaysPermission,
      pendingStartOnResume: pendingStartOnResume ?? this.pendingStartOnResume,
      pendingStopReconciliation:
          pendingStopReconciliation ?? this.pendingStopReconciliation,
      permissionStatus: permissionStatus ?? this.permissionStatus,
      hasOperationalTrip: hasOperationalTrip ?? this.hasOperationalTrip,
      isPermissionActionInProgress:
          isPermissionActionInProgress ?? this.isPermissionActionInProgress,
    );
  }

  factory DriverBackgroundTrackingRuntimeState.initial() {
    return const DriverBackgroundTrackingRuntimeState(
      isBackgroundTrackingArmed: false,
      needsAlwaysPermission: false,
      pendingStartOnResume: false,
      pendingStopReconciliation: false,
      permissionStatus: DriverTrackingPermissionStatus.denied,
      hasOperationalTrip: false,
      isPermissionActionInProgress: false,
    );
  }
}

class DriverBackgroundTrackingRuntimeController
    extends StateNotifier<DriverBackgroundTrackingRuntimeState> {
  DriverBackgroundTrackingRuntimeController({
    required this.getCurrentUserId,
    required this.getDriverStatusForDriver,
    required this.watchActiveTripForDriver,
    required this.locationSharingCoordinator,
    required this.driverTrackingPermissionService,
    required this.shouldShareDriverLocation,
    required this.isBackgroundTrackingTripState,
  }) : super(DriverBackgroundTrackingRuntimeState.initial());

  final GetCurrentUserId getCurrentUserId;
  final GetDriverStatusForDriver getDriverStatusForDriver;
  final WatchActiveTripForDriver watchActiveTripForDriver;
  final DriverLocationSharingCoordinator locationSharingCoordinator;
  final DriverTrackingPermissionService driverTrackingPermissionService;
  final ShouldShareDriverLocation shouldShareDriverLocation;
  final IsBackgroundTrackingTripState isBackgroundTrackingTripState;

  static const _logger = AppLogger(
    'DriverBackgroundTrackingRuntimeController',
  );

  StreamSubscription<Trip?>? _tripSubscription;
  String? _driverId;
  bool _isRuntimeActive = false;
  bool _isAvailable = false;
  bool _isForeground = true;
  Trip? _activeTrip;

  Future<void> activate() async {
    final driverId = getCurrentUserId();
    if (driverId == null || driverId.isEmpty) {
      _logger.warn('Sem driverId para ativar runtime global do motorista.');
      return;
    }
    if (_isRuntimeActive && _driverId == driverId) {
      _logger.debug(
        'Runtime global do motorista já está ativo.',
        driverId: driverId,
      );
      await _refreshPermissionStatus(reason: 'activate-reuse');
      return;
    }
    await _deactivateInternal(shouldStopCoordinator: _isRuntimeActive);
    _isRuntimeActive = true;
    _driverId = driverId;
    _isForeground = _isLifecycleForeground(
      WidgetsBinding.instance.lifecycleState,
    );
    _logger.info(
      'A ativar runtime global de tracking do motorista.',
      driverId: driverId,
    );

    final permissionStatus = await _refreshPermissionStatus(
      reason: 'activate',
    );
    _isAvailable = await _loadAvailability(driverId);
    await locationSharingCoordinator.updateAppVisibility(
      isForeground: _isForeground,
    );
    await locationSharingCoordinator.updateBackgroundCapability(
      canTrackInBackground:
          permissionStatus == DriverTrackingPermissionStatus.alwaysGranted,
    );
    await locationSharingCoordinator.setDriverContext(
      driverId: driverId,
      isAvailable: _isAvailable,
    );
    await _reconcileTripSnapshot(driverId, reason: 'activate');
    await _startTripSubscription(driverId);
    _updateState();
  }

  Future<void> deactivate() async {
    if (!_isRuntimeActive && _driverId == null) {
      state = DriverBackgroundTrackingRuntimeState.initial();
      return;
    }
    await _deactivateInternal(shouldStopCoordinator: true);
    state = DriverBackgroundTrackingRuntimeState.initial();
  }

  Future<void> handleAppLifecycleState(AppLifecycleState lifecycleState) async {
    final nextIsForeground = _isLifecycleForeground(lifecycleState);
    if (!_isRuntimeActive) {
      _isForeground = nextIsForeground;
      return;
    }
    if (nextIsForeground == _isForeground &&
        lifecycleState != AppLifecycleState.resumed) {
      return;
    }
    _isForeground = nextIsForeground;
    final driverId = _driverId;
    if (driverId == null || driverId.isEmpty) {
      return;
    }
    if (lifecycleState == AppLifecycleState.resumed) {
      _logger.info(
        'App retomou. A reconciliar tracking do motorista.',
        driverId: driverId,
      );
      await _refreshPermissionStatus(reason: 'resume');
      await _reconcileTripSnapshot(
        driverId,
        reason: 'resume-reconciliation',
      );
      await locationSharingCoordinator.updateAppVisibility(isForeground: true);
      if (state.pendingStartOnResume &&
          locationSharingCoordinator.isStreaming) {
        _logger.info(
          'Tracking pendente foi armado ao voltar a foreground.',
          driverId: driverId,
        );
      }
      _updateState(
        pendingStartOnResume: false,
        pendingStopReconciliation: false,
      );
      await _startTripSubscription(driverId);
      return;
    }
    if (lifecycleState == AppLifecycleState.paused ||
        lifecycleState == AppLifecycleState.hidden ||
        lifecycleState == AppLifecycleState.detached) {
      await locationSharingCoordinator.updateAppVisibility(
        isForeground: false,
      );
      final shouldShareInBackground = _shouldShare(
        isForeground: false,
        permissionStatus: state.permissionStatus,
      );
      final pendingStartOnResume =
          shouldShareInBackground && !locationSharingCoordinator.isStreaming;
      if (pendingStartOnResume) {
        _logger.warn(
          'Tracking operacional pendente até a app voltar a foreground.',
          driverId: driverId,
        );
      }
      _updateState(
        pendingStartOnResume: pendingStartOnResume,
        pendingStopReconciliation: state.hasOperationalTrip,
      );
    }
  }

  void logDisclosureShown() {
    _logger.warn(
      'Disclosure de localização em segundo plano mostrada ao motorista.',
      driverId: _driverId,
    );
  }

  void handlePermissionDisclosureDeferred() {
    _logger.warn(
      'Disclosure de localização em segundo plano adiada pelo motorista.',
      driverId: _driverId,
    );
  }

  Future<void> handlePermissionDisclosureAccepted() async {
    _logger.info(
      'Disclosure de localização em segundo plano aceite pelo motorista.',
      driverId: _driverId,
    );
    state = state.copyWith(isPermissionActionInProgress: true);
    try {
      var permissionStatus = await driverTrackingPermissionService.getStatus();
      if (permissionStatus == DriverTrackingPermissionStatus.denied) {
        permissionStatus = await driverTrackingPermissionService
            .requestForegroundPermission();
      }
      if (permissionStatus == DriverTrackingPermissionStatus.foregroundOnly) {
        permissionStatus = await driverTrackingPermissionService
            .requestAlwaysPermission();
      }
      await _refreshPermissionStatus(
        reason: 'disclosure-accepted',
        fallbackStatus: permissionStatus,
      );
      if (_isRuntimeActive && _driverId != null) {
        await locationSharingCoordinator.updateAppVisibility(
          isForeground: _isForeground,
        );
        await locationSharingCoordinator.updateTripState(_activeTrip?.state);
      }
      _updateState();
    } finally {
      if (mounted) {
        state = state.copyWith(isPermissionActionInProgress: false);
      }
    }
  }

  Future<void> openPermissionSettings() async {
    state = state.copyWith(isPermissionActionInProgress: true);
    try {
      final status = await driverTrackingPermissionService.getStatus();
      if (status == DriverTrackingPermissionStatus.serviceDisabled) {
        await driverTrackingPermissionService.openLocationSettings();
      } else {
        await driverTrackingPermissionService.openAppSettings();
      }
      await _refreshPermissionStatus(
        reason: 'open-settings',
        fallbackStatus: status,
      );
      _updateState();
    } finally {
      if (mounted) {
        state = state.copyWith(isPermissionActionInProgress: false);
      }
    }
  }

  Future<void> _startTripSubscription(String driverId) async {
    await _tripSubscription?.cancel();
    _tripSubscription = watchActiveTripForDriver(driverId).listen(
      (trip) {
        unawaited(_applyTripSnapshot(trip, source: 'live-stream'));
      },
      onError: (error, stackTrace) {
        _logger.error(
          'Erro ao observar viagem ativa do runtime global.',
          driverId: driverId,
          error: error,
          stackTrace: stackTrace is StackTrace ? stackTrace : null,
        );
      },
    );
  }

  Future<void> _reconcileTripSnapshot(
    String driverId, {
    required String reason,
  }) async {
    try {
      final trip = await watchActiveTripForDriver(driverId).first;
      await _applyTripSnapshot(trip, source: reason);
    } catch (error, stackTrace) {
      _logger.error(
        'Falha ao reconciliar viagem ativa do motorista.',
        driverId: driverId,
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  Future<void> _applyTripSnapshot(
    Trip? trip, {
    required String source,
  }) async {
    final driverId = _driverId;
    if (!_isRuntimeActive || driverId == null || driverId.isEmpty) {
      return;
    }
    _activeTrip = trip;
    final hasOperationalTrip = isBackgroundTrackingTripState(trip?.state);
    try {
      await locationSharingCoordinator.updateTripState(trip?.state);
    } catch (error, stackTrace) {
      _logger.error(
        'Erro ao sincronizar estado da viagem com o runtime global.',
        driverId: driverId,
        tripId: trip?.id,
        error: error,
        stackTrace: stackTrace,
      );
    }
    var permissionStatus = state.permissionStatus;
    if (hasOperationalTrip &&
        permissionStatus != DriverTrackingPermissionStatus.alwaysGranted) {
      permissionStatus = await _refreshPermissionStatus(reason: source);
    }
    final pendingStartOnResume =
        !_isForeground &&
        _shouldShare(
          isForeground: false,
          permissionStatus: permissionStatus,
        ) &&
        !locationSharingCoordinator.isStreaming;
    if (pendingStartOnResume) {
      _logger.warn(
        'Tracking operacional continua pendente até regressar a foreground.',
        driverId: driverId,
        tripId: trip?.id,
      );
    }
    _updateState(
      permissionStatus: permissionStatus,
      hasOperationalTrip: hasOperationalTrip,
      pendingStartOnResume: pendingStartOnResume,
      pendingStopReconciliation: hasOperationalTrip
          ? state.pendingStopReconciliation
          : false,
    );
  }

  Future<DriverTrackingPermissionStatus> _refreshPermissionStatus({
    required String reason,
    DriverTrackingPermissionStatus? fallbackStatus,
  }) async {
    final status = await driverTrackingPermissionService.getStatus().catchError(
      (error) {
        _logger.error(
          'Erro ao obter estado de permissão de tracking.',
          driverId: _driverId,
          error: error,
        );
        return fallbackStatus ?? state.permissionStatus;
      },
    );
    if (_driverId != null) {
      _logger.debug(
        'Permissão de tracking atualizada ($reason): ${status.name}.',
        driverId: _driverId,
      );
    }
    await locationSharingCoordinator.updateBackgroundCapability(
      canTrackInBackground:
          status == DriverTrackingPermissionStatus.alwaysGranted,
    );
    _updateState(permissionStatus: status);
    return status;
  }

  Future<bool> _loadAvailability(String driverId) async {
    try {
      final status = await getDriverStatusForDriver(driverId);
      return status?.isAvailable ?? false;
    } catch (error, stackTrace) {
      _logger.error(
        'Erro ao carregar disponibilidade inicial do motorista.',
        driverId: driverId,
        error: error,
        stackTrace: stackTrace,
      );
      return false;
    }
  }

  bool _shouldShare({
    required bool isForeground,
    required DriverTrackingPermissionStatus permissionStatus,
  }) {
    return shouldShareDriverLocation(
      isAvailable: _isAvailable,
      tripState: _activeTrip?.state,
      isAppInForeground: isForeground,
      canTrackInBackground:
          permissionStatus == DriverTrackingPermissionStatus.alwaysGranted,
      permissionStatus: permissionStatus,
    );
  }

  bool _isLifecycleForeground(AppLifecycleState? lifecycleState) {
    return lifecycleState != AppLifecycleState.paused &&
        lifecycleState != AppLifecycleState.hidden &&
        lifecycleState != AppLifecycleState.detached;
  }

  void _updateState({
    bool? pendingStartOnResume,
    bool? pendingStopReconciliation,
    DriverTrackingPermissionStatus? permissionStatus,
    bool? hasOperationalTrip,
  }) {
    final resolvedPermissionStatus = permissionStatus ?? state.permissionStatus;
    final resolvedHasOperationalTrip =
        hasOperationalTrip ?? state.hasOperationalTrip;
    final resolvedPendingStartOnResume =
        pendingStartOnResume ?? state.pendingStartOnResume;
    final resolvedPendingStopReconciliation =
        pendingStopReconciliation ?? state.pendingStopReconciliation;
    final needsAlwaysPermission =
        resolvedHasOperationalTrip &&
        resolvedPermissionStatus !=
            DriverTrackingPermissionStatus.alwaysGranted;
    final isBackgroundTrackingArmed =
        resolvedHasOperationalTrip &&
        resolvedPermissionStatus ==
            DriverTrackingPermissionStatus.alwaysGranted &&
        locationSharingCoordinator.isStreaming &&
        !resolvedPendingStartOnResume;
    state = state.copyWith(
      permissionStatus: resolvedPermissionStatus,
      hasOperationalTrip: resolvedHasOperationalTrip,
      pendingStartOnResume: resolvedPendingStartOnResume,
      pendingStopReconciliation: resolvedPendingStopReconciliation,
      needsAlwaysPermission: needsAlwaysPermission,
      isBackgroundTrackingArmed: isBackgroundTrackingArmed,
    );
  }

  Future<void> _deactivateInternal({
    required bool shouldStopCoordinator,
  }) async {
    await _tripSubscription?.cancel();
    _tripSubscription = null;
    _activeTrip = null;
    _isAvailable = false;
    if (shouldStopCoordinator) {
      await locationSharingCoordinator.stopAndReset();
    }
    _driverId = null;
    _isRuntimeActive = false;
  }

  @override
  void dispose() {
    unawaited(_tripSubscription?.cancel());
    super.dispose();
  }
}

final driverBackgroundTrackingRuntimeControllerProvider =
    StateNotifierProvider<
      DriverBackgroundTrackingRuntimeController,
      DriverBackgroundTrackingRuntimeState
    >((ref) {
      return DriverBackgroundTrackingRuntimeController(
        getCurrentUserId: ref.watch(getCurrentUserIdProvider),
        getDriverStatusForDriver: ref.watch(getDriverStatusForDriverProvider),
        watchActiveTripForDriver: ref.watch(watchActiveTripForDriverProvider),
        locationSharingCoordinator: ref.watch(
          driverLocationSharingCoordinatorProvider,
        ),
        driverTrackingPermissionService: ref.watch(
          driverTrackingPermissionServiceProvider,
        ),
        shouldShareDriverLocation: ref.watch(shouldShareDriverLocationProvider),
        isBackgroundTrackingTripState: ref.watch(
          isBackgroundTrackingTripStateProvider,
        ),
      );
    });
