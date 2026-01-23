import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/domain/providers/auth_domain_providers.dart';
import '../../../auth/domain/usecases/get_current_user_id.dart';
import '../../domain/entities/driver_status.dart';
import '../../domain/providers/driver_domain_providers.dart';
import '../../domain/usecases/driver_location_streamer.dart';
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
    required this.locationStreamer,
  }) : super(DriverHomeState.initial()) {
    _loadInitialState();
  }

  final GetCurrentUserId getCurrentUserId;
  final GetDriverStatusForDriver getDriverStatusForDriver;
  final SaveDriverStatusForDriver saveDriverStatusForDriver;
  final DriverLocationStreamer locationStreamer;

  String? _driverId;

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
      final status = await getDriverStatusForDriver(driverId);
      final isAvailable = status?.isAvailable ?? false;
      state = state.copyWith(
        isAvailable: isAvailable,
        isLoading: false,
        clearError: true,
      );
      if (isAvailable) {
        await _startStreaming(driverId);
      }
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
      if (isAvailable) {
        await _startStreaming(driverId);
      } else {
        await locationStreamer.stop();
      }
      state = state.copyWith(
        isAvailable: isAvailable,
        isLoading: false,
        isStreaming: locationStreamer.isRunning,
      );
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

  Future<void> _startStreaming(String driverId) async {
    try {
      await locationStreamer.start(
        driverId: driverId,
        interval: const Duration(seconds: 30),
        distanceThresholdMeters: 25,
      );
      state = state.copyWith(isStreaming: true);
    } catch (error) {
      developer.log(
        'Erro ao iniciar streaming de localização: $error',
        name: 'DriverHomeController',
      );
      state = state.copyWith(
        isStreaming: false,
        errorType: DriverHomeErrorType.locationFailed,
      );
    }
  }
}

final driverHomeControllerProvider =
    StateNotifierProvider<DriverHomeController, DriverHomeState>((ref) {
  return DriverHomeController(
    getCurrentUserId: ref.watch(getCurrentUserIdProvider),
    getDriverStatusForDriver: ref.watch(getDriverStatusForDriverProvider),
    saveDriverStatusForDriver: ref.watch(saveDriverStatusForDriverProvider),
    locationStreamer: ref.watch(driverLocationStreamerProvider),
  );
});
