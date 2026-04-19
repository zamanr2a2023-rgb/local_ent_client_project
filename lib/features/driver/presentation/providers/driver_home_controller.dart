import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/application/providers/auth_domain_providers.dart';
import '../../../auth/domain/usecases/get_current_user_id.dart';
import '../../domain/entities/driver_status.dart';
import '../../domain/entities/driver_tracking_failure.dart';
import '../../application/providers/driver_domain_providers.dart';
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
    _trackingFailureSubscription = locationSharingCoordinator.failures.listen(
      _handleTrackingFailure,
    );
    _loadInitialState();
  }

  final GetCurrentUserId getCurrentUserId;
  final GetDriverStatusForDriver getDriverStatusForDriver;
  final SaveDriverStatusForDriver saveDriverStatusForDriver;
  final DriverLocationSharingCoordinator locationSharingCoordinator;

  String? _driverId;
  static const _availabilitySyncWarningThreshold = Duration(seconds: 5);
  static const _unavailablePersistRetryDelay = Duration(milliseconds: 200);
  static const _unavailablePersistMaxAttempts = 3;
  int _retryAttempts = 0;
  static const int _maxRetryAttempts = 5;
  bool _isLoadingInitialState = false;
  bool _isAvailabilityToggleInFlight = false;
  bool _hasAttemptedStatusBackfill = false;
  int _latestAvailabilityRequestId = 0;
  late final StreamSubscription<DriverTrackingFailure>
  _trackingFailureSubscription;

  Future<void> _loadInitialState() async {
    if (_isLoadingInitialState) {
      developer.log(
        'Carga inicial já em curso. A ignorar pedido adicional.',
        name: 'DriverHomeController',
      );
      return;
    }
    _isLoadingInitialState = true;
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
      _scheduleRetryIfNeeded();
      _isLoadingInitialState = false;
      return;
    }
    _driverId = driverId;
    _retryAttempts = 0;
    try {
      final status = await getDriverStatusForDriver(driverId);
      final isAvailable = status?.isAvailable ?? false;
      final needsStatusBackfill =
          status == null ||
          status.isActive == null ||
          status.availabilityEnabled == null;
      if (needsStatusBackfill && !_hasAttemptedStatusBackfill) {
        _hasAttemptedStatusBackfill = true;
        await saveDriverStatusForDriver(
          driverId,
          DriverStatus(
            isAvailable: isAvailable,
            isActive: status?.isActive,
            availabilityEnabled: status?.availabilityEnabled,
          ),
        );
      } else if (needsStatusBackfill) {
        developer.log(
          'Backfill de driverStatus já tentado nesta sessão. Sem nova escrita.',
          name: 'DriverHomeController',
        );
      }
      state = state.copyWith(
        isAvailable: isAvailable,
        isLoading: false,
        clearError: true,
        isStreaming: locationSharingCoordinator.isStreaming,
      );
      final requestId = ++_latestAvailabilityRequestId;
      unawaited(
        _syncAvailabilitySharingAndUpdateState(
          isAvailable: isAvailable,
          requestId: requestId,
        ),
      );
    } catch (error) {
      developer.log(
        'Erro ao carregar estado do motorista: $error',
        name: 'DriverHomeController',
      );
      state = state.copyWith(
        isLoading: false,
        errorType: DriverHomeErrorType.loadFailed,
      );
    } finally {
      _isLoadingInitialState = false;
    }
  }

  Future<void> refresh() async {
    await _loadInitialState();
  }

  void _scheduleRetryIfNeeded() {
    if (_retryAttempts >= _maxRetryAttempts) {
      return;
    }
    _retryAttempts += 1;
    Future.delayed(const Duration(seconds: 2), () {
      if (_driverId != null) {
        return;
      }
      _loadInitialState();
    });
  }

  Future<void> toggleAvailability(bool isAvailable) async {
    if (_isAvailabilityToggleInFlight) {
      developer.log(
        'Toggle de disponibilidade ignorado porque já existe uma atualização em curso.',
        name: 'DriverHomeController',
      );
      return;
    }
    if (!state.isLoading && state.isAvailable == isAvailable) {
      developer.log(
        'Toggle de disponibilidade ignorado sem alteração efetiva ($isAvailable).',
        name: 'DriverHomeController',
      );
      return;
    }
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
    final requestId = ++_latestAvailabilityRequestId;
    _isAvailabilityToggleInFlight = true;
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      if (isAvailable) {
        await _syncAvailabilitySharing(isAvailable);
        final isStreaming = locationSharingCoordinator.isStreaming;
        if (!isStreaming) {
          developer.log(
            'Tracking não ficou armado durante toggle=true. '
            'A reverter para indisponível.',
            name: 'DriverHomeController',
          );
          await _revertAvailabilityToUnavailable(requestId: requestId);
          return;
        }
      }
      await saveDriverStatusForDriver(
        driverId,
        DriverStatus(isAvailable: isAvailable),
      );
      state = state.copyWith(
        isAvailable: isAvailable,
        isLoading: false,
        isStreaming: locationSharingCoordinator.isStreaming,
      );
      if (isAvailable) {
        return;
      }
      unawaited(
        _syncAvailabilitySharingAndUpdateState(
          isAvailable: isAvailable,
          requestId: requestId,
        ),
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
    } finally {
      _isAvailabilityToggleInFlight = false;
    }
  }

  Future<void> _syncAvailabilitySharing(bool isAvailable) async {
    final stopwatch = Stopwatch()..start();
    try {
      if (_driverId == null) {
        final driverId = getCurrentUserId();
        if (driverId == null) {
          throw StateError('Driver ID indisponível para partilha.');
        }
        _driverId = driverId;
      }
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

  /// Ignora resultados assíncronos de sincronização que já não representam
  /// o estado atual: quando existe um pedido mais recente (requestId) ou quando
  /// o estado local já mudou de disponibilidade.
  bool _isOutdatedAvailabilityRequest({
    required int requestId,
    required bool isAvailable,
  }) {
    return requestId != _latestAvailabilityRequestId ||
        state.isAvailable != isAvailable;
  }

  bool _isOutdatedAvailableRequest(int requestId) {
    return _isOutdatedAvailabilityRequest(
      requestId: requestId,
      isAvailable: true,
    );
  }

  int _retryBackoffMultiplier(int attempt) {
    var multiplier = 1;
    for (var index = 1; index < attempt; index += 1) {
      multiplier *= 2;
    }
    return multiplier;
  }

  Future<void> _syncAvailabilitySharingAndUpdateState({
    required bool isAvailable,
    required int requestId,
  }) async {
    try {
      await _syncAvailabilitySharing(isAvailable);
      if (_isOutdatedAvailabilityRequest(
        requestId: requestId,
        isAvailable: isAvailable,
      )) {
        return;
      }
      final isStreaming = locationSharingCoordinator.isStreaming;
      if (isAvailable && !isStreaming) {
        developer.log(
          'Disponibilidade ativa sem stream RTDB armado. '
          'A reverter driverStatus para indisponível.',
          name: 'DriverHomeController',
        );
        await _revertAvailabilityToUnavailable(requestId: requestId);
        return;
      }
      state = state.copyWith(
        isStreaming: isStreaming,
      );
    } catch (error) {
      developer.log(
        'Falha ao sincronizar disponibilidade com tracking ativo: $error',
        name: 'DriverHomeController',
      );
      if (_isOutdatedAvailabilityRequest(
        requestId: requestId,
        isAvailable: isAvailable,
      )) {
        return;
      }
      if (isAvailable) {
        await _revertAvailabilityToUnavailable(requestId: requestId);
        return;
      }
      state = state.copyWith(errorType: DriverHomeErrorType.locationFailed);
    }
  }

  Future<void> _revertAvailabilityToUnavailable({
    required int requestId,
  }) async {
    if (_isOutdatedAvailableRequest(requestId)) {
      return;
    }
    final driverId = _driverId;
    try {
      await locationSharingCoordinator.updateAvailability(false);
    } catch (error) {
      developer.log(
        'Falha ao reverter disponibilidade no coordenador de tracking: $error',
        name: 'DriverHomeController',
      );
    }
    if (_isOutdatedAvailableRequest(requestId)) {
      return;
    }
    if (driverId == null) {
      state = state.copyWith(
        isAvailable: false,
        isStreaming: locationSharingCoordinator.isStreaming,
        errorType: DriverHomeErrorType.locationFailed,
      );
      return;
    }
    var revertSaved = false;
    Object? lastSaveError;
    var attempt = 1;
    while (attempt <= _unavailablePersistMaxAttempts && !revertSaved) {
      if (_isOutdatedAvailableRequest(requestId)) {
        return;
      }
      try {
        await saveDriverStatusForDriver(
          driverId,
          const DriverStatus(isAvailable: false),
        );
        revertSaved = true;
      } catch (error) {
        lastSaveError = error;
        developer.log(
          'Falha ao reverter driverStatus para indisponível '
          '(tentativa $attempt/$_unavailablePersistMaxAttempts): $error',
          name: 'DriverHomeController',
        );
        if (attempt < _unavailablePersistMaxAttempts) {
          final backoffMultiplier = _retryBackoffMultiplier(attempt);
          await Future<void>.delayed(
            _unavailablePersistRetryDelay * backoffMultiplier,
          );
        }
      }
      attempt += 1;
    }
    if (!revertSaved) {
      state = state.copyWith(
        isAvailable: false,
        isStreaming: locationSharingCoordinator.isStreaming,
        errorType: DriverHomeErrorType.updateFailed,
      );
      developer.log(
        'Reversão de driverStatus esgotou tentativas: $lastSaveError',
        name: 'DriverHomeController',
      );
      return;
    }
    if (_isOutdatedAvailableRequest(requestId)) {
      return;
    }
    state = state.copyWith(
      isAvailable: false,
      isStreaming: locationSharingCoordinator.isStreaming,
      errorType: DriverHomeErrorType.locationFailed,
    );
  }

  void _handleTrackingFailure(DriverTrackingFailure failure) {
    final driverId = _driverId;
    if (driverId == null || failure.driverId != driverId) {
      return;
    }
    developer.log(
      'Falha crítica de tracking recebida na home do motorista. '
      'action=${failure.action} path=${failure.path} '
      'authUid=${failure.currentAuthenticatedUid ?? 'none'} '
      'targetUserId=${failure.targetUserId ?? 'unknown'} '
      'mismatch=${failure.hasAuthMismatch}',
      name: 'DriverHomeController',
    );
    state = state.copyWith(
      isAvailable: false,
      isLoading: false,
      isStreaming: false,
      errorType: DriverHomeErrorType.locationFailed,
    );
  }

  @override
  void dispose() {
    unawaited(_trackingFailureSubscription.cancel());
    super.dispose();
  }
}

final driverHomeControllerProvider =
    StateNotifierProvider<DriverHomeController, DriverHomeState>((ref) {
      return DriverHomeController(
        getCurrentUserId: ref.watch(getCurrentUserIdProvider),
        getDriverStatusForDriver: ref.watch(getDriverStatusForDriverProvider),
        saveDriverStatusForDriver: ref.watch(saveDriverStatusForDriverProvider),
        locationSharingCoordinator: ref.watch(
          driverLocationSharingCoordinatorProvider,
        ),
      );
    });
