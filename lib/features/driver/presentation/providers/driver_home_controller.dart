import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/domain/providers/auth_domain_providers.dart';
import '../../../auth/domain/usecases/get_current_user_id.dart';
import '../../domain/entities/driver_status.dart';
import '../../domain/providers/driver_domain_providers.dart';
import '../../domain/services/driver_location_sharing_coordinator.dart';
import '../../domain/usecases/get_driver_status_for_driver.dart';
import '../../domain/usecases/save_driver_status_for_driver.dart';

enum DriverHomeErrorType {
  missingDriverId,
  loadFailed,
  updateFailed,
  locationFailed,
}

class DriverHomeState {
  const DriverHomeState({
    required this.isAvailable,
    required this.isLoading,
    this.errorType,
    required this.isStreaming,
  });

  final bool isAvailable;
  final bool isLoading;
  final DriverHomeErrorType? errorType;
  final bool isStreaming;

  DriverHomeState copyWith({
    bool? isAvailable,
    bool? isLoading,
    DriverHomeErrorType? errorType,
    bool clearError = false,
    bool? isStreaming,
  }) {
    return DriverHomeState(
      isAvailable: isAvailable ?? this.isAvailable,
      isLoading: isLoading ?? this.isLoading,
      errorType: clearError ? null : errorType ?? this.errorType,
      isStreaming: isStreaming ?? this.isStreaming,
    );
  }

  factory DriverHomeState.initial() {
    return const DriverHomeState(
      isAvailable: false,
      isLoading: true,
      isStreaming: false,
    );
  }
}

class DriverHomeController extends StateNotifier<DriverHomeState> {
  DriverHomeController({
    required this.getCurrentUserId,
    required this.getDriverStatusForDriver,
    required this.saveDriverStatusForDriver,
    required this.locationSharingCoordinator,
  }) : super(DriverHomeState.initial()) {
    _loadInitialState();
  }

  final GetCurrentUserId getCurrentUserId;
  final GetDriverStatusForDriver getDriverStatusForDriver;
  final SaveDriverStatusForDriver saveDriverStatusForDriver;
  final DriverLocationSharingCoordinator locationSharingCoordinator;

  String? _driverId;
  static const _availabilitySyncWarningThreshold = Duration(seconds: 5);

  Future<void> _loadInitialState() async {
    developer.log(
      'A carregar estado inicial da home do motorista.',
      name: 'DriverHomeController',
    );
    state = state.copyWith(isLoading: true, clearError: true);
    final driverId = getCurrentUserId();
    if (driverId == null) {
      developer.log(
        'Não foi possível obter o ID do motorista.',
        name: 'DriverHomeController',
      );
      state = state.copyWith(
        isLoading: false,
        errorType: DriverHomeErrorType.missingDriverId,
      );
      return;
    }
    _driverId = driverId;
    try {
      await locationSharingCoordinator.setDriverContext(driverId);
      final status = await getDriverStatusForDriver(driverId);
      final isAvailable = status?.isAvailable ?? false;
      final needsStatusBackfill =
          status == null ||
          status.isActive == null ||
          status.availabilityEnabled == null;
      if (needsStatusBackfill) {
        await saveDriverStatusForDriver(
          driverId,
          DriverStatus(
            isAvailable: isAvailable,
            isActive: status?.isActive,
            availabilityEnabled: status?.availabilityEnabled,
          ),
        );
      }
      state = state.copyWith(
        isAvailable: isAvailable,
        isLoading: false,
        clearError: true,
        isStreaming: locationSharingCoordinator.isStreaming,
      );
      unawaited(_syncAvailabilitySharingAndUpdateState(isAvailable));
    } catch (error) {
      developer.log(
        'Erro ao carregar estado do motorista: $error',
        name: 'DriverHomeController',
      );
      state = state.copyWith(
        isLoading: false,
        errorType: DriverHomeErrorType.loadFailed,
      );
    }
  }

  Future<void> toggleAvailability(bool isAvailable) async {
    final driverId = _driverId;
    if (driverId == null) {
      state = state.copyWith(
        isLoading: false,
        errorType: DriverHomeErrorType.missingDriverId,
      );
      return;
    }
    developer.log(
      'A atualizar disponibilidade para $isAvailable.',
      name: 'DriverHomeController',
    );
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await saveDriverStatusForDriver(
        driverId,
        DriverStatus(isAvailable: isAvailable),
      );
      state = state.copyWith(
        isAvailable: isAvailable,
        isLoading: false,
        isStreaming: locationSharingCoordinator.isStreaming,
      );
      unawaited(_syncAvailabilitySharingAndUpdateState(isAvailable));
    } catch (error) {
      developer.log(
        'Erro ao atualizar disponibilidade: $error',
        name: 'DriverHomeController',
      );
      state = state.copyWith(
        isLoading: false,
        errorType: DriverHomeErrorType.updateFailed,
      );
    }
  }

  Future<void> _syncAvailabilitySharing(bool isAvailable) async {
    final stopwatch = Stopwatch()..start();
    try {
      await locationSharingCoordinator.updateAvailability(isAvailable);
      stopwatch.stop();
      if (stopwatch.elapsed > _availabilitySyncWarningThreshold) {
        developer.log(
          'Sincronização de partilha de localização demorou '
          '${stopwatch.elapsedMilliseconds}ms.',
          name: 'DriverHomeController',
        );
      }
    } catch (error) {
      stopwatch.stop();
      developer.log(
        'Erro ao sincronizar partilha de localização: $error',
        name: 'DriverHomeController',
      );
      rethrow;
    }
  }

  Future<void> _syncAvailabilitySharingAndUpdateState(
    bool isAvailable,
  ) async {
    try {
      await _syncAvailabilitySharing(isAvailable);
      state = state.copyWith(
        isStreaming: locationSharingCoordinator.isStreaming,
      );
    } catch (error) {
      state = state.copyWith(errorType: DriverHomeErrorType.locationFailed);
    }
  }
}

final driverHomeControllerProvider =
    StateNotifierProvider<DriverHomeController, DriverHomeState>((ref) {
  return DriverHomeController(
    getCurrentUserId: ref.watch(getCurrentUserIdProvider),
    getDriverStatusForDriver: ref.watch(getDriverStatusForDriverProvider),
    saveDriverStatusForDriver: ref.watch(saveDriverStatusForDriverProvider),
    locationSharingCoordinator:
        ref.watch(driverLocationSharingCoordinatorProvider),
  );
});
