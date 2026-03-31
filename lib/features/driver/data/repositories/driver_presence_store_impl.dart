import 'dart:async';

import 'package:firebase_database/firebase_database.dart';

import '../../../../core/data/firebase/realtime_db_service.dart';
import '../../../../core/data/paths/driver_presence_realtime_path.dart';
import '../../../../core/logging/app_logger.dart';
import '../../domain/repositories/driver_presence_store.dart';

class DriverPresenceStoreImpl implements DriverPresenceStore {
  DriverPresenceStoreImpl(this._realtimeDbService);

  final RealtimeDbService _realtimeDbService;
  static const _logger = AppLogger('DriverPresenceStoreImpl');

  StreamSubscription<bool>? _connectionSubscription;
  final Set<Future<void>> _pendingConnectionUpdates = <Future<void>>{};
  String? _activeDriverId;
  bool _lastAvailability = false;
  int _sessionGeneration = 0;

  @override
  Future<void> startSession({
    required String driverId,
    required bool isAvailable,
  }) async {
    if (_activeDriverId == driverId && _connectionSubscription != null) {
      _logger.debug(
        'Sessão de presença já ativa para $driverId. A sincronizar disponibilidade.',
        driverId: driverId,
      );
      await syncAvailability(driverId: driverId, isAvailable: isAvailable);
      return;
    }

    await _disposeCurrentSession(markOffline: false);

    _activeDriverId = driverId;
    _lastAvailability = isAvailable;
    final sessionGeneration = ++_sessionGeneration;
    _logger.info(
      'A iniciar sessão de presença do condutor $driverId.',
      driverId: driverId,
    );

    _connectionSubscription = _realtimeDbService.watchConnectionState().listen((
      isConnected,
    ) {
      _trackConnectionUpdate(
        _handleConnectionUpdate(
          driverId: driverId,
          isConnected: isConnected,
          sessionGeneration: sessionGeneration,
        ),
      );
    });
  }

  @override
  Future<void> syncAvailability({
    required String driverId,
    required bool isAvailable,
  }) async {
    if (!_isActiveSession(driverId: driverId)) {
      _logger.debug(
        'Disponibilidade ignorada para sessão inativa de $driverId.',
        driverId: driverId,
      );
      return;
    }
    if (_activeDriverId == driverId && _lastAvailability == isAvailable) {
      _logger.debugSampled(
        'Disponibilidade já sincronizada para $driverId. Sem write adicional.',
        sampleKey: 'sync_availability_skip:$driverId',
        sampleRate: 0.2,
        driverId: driverId,
      );
      return;
    }
    _lastAvailability = isAvailable;
    final path = driverPresenceRealtimePath(driverId);
    _logger.info(
      'A sincronizar disponibilidade operacional para $driverId: $isAvailable.',
      driverId: driverId,
    );
    await _realtimeDbService.updateValue(
      path: path,
      value: {
        'operationalAvailability': isAvailable,
        'availabilitySource': 'driverStatus',
      },
    );
  }

  @override
  Future<void> updateHeartbeat(String driverId) async {
    if (!_isActiveSession(driverId: driverId)) {
      _logger.debugSampled(
        'Heartbeat ignorado para sessão inativa de $driverId.',
        sampleKey: 'presence_heartbeat_skip:$driverId',
        sampleRate: 0.2,
        driverId: driverId,
      );
      return;
    }
    final path = driverPresenceRealtimePath(driverId);
    _logger.debugSampled(
      'Heartbeat de presença recebido para $driverId.',
      sampleKey: 'presence_heartbeat:$driverId',
      sampleRate: 0.1,
      driverId: driverId,
    );
    await _realtimeDbService.updateValue(
      path: path,
      value: {
        'lastHeartbeatAt': ServerValue.timestamp,
        'lastSeenAt': ServerValue.timestamp,
      },
    );
  }

  @override
  Future<void> stopSession(String driverId) async {
    _logger.info(
      'A terminar sessão de presença do condutor $driverId.',
      driverId: driverId,
    );
    await _disposeCurrentSession(markOffline: true);
  }

  Future<void> _handleConnectionUpdate({
    required String driverId,
    required bool isConnected,
    required int sessionGeneration,
  }) async {
    if (!_isActiveSession(
      driverId: driverId,
      sessionGeneration: sessionGeneration,
    )) {
      _logger.debug(
        'Evento de ligação ignorado para sessão obsoleta de $driverId.',
        driverId: driverId,
      );
      return;
    }

    final path = driverPresenceRealtimePath(driverId);
    if (isConnected) {
      _logger.info(
        'RTDB ligado para $driverId. A configurar presença online e onDisconnect.',
        driverId: driverId,
      );
      await _realtimeDbService.setOnDisconnect(
        path: path,
        value: {
          'state': 'offline',
          'isConnected': false,
          'lastDisconnectedAt': ServerValue.timestamp,
          'updatedAt': ServerValue.timestamp,
        },
      );
      if (!_isActiveSession(
        driverId: driverId,
        sessionGeneration: sessionGeneration,
      )) {
        _logger.debug(
          'Sessão de $driverId foi encerrada antes da write online.',
          driverId: driverId,
        );
        return;
      }
      await _realtimeDbService.updateValue(
        path: path,
        value: {
          'state': 'online',
          'isConnected': true,
          'operationalAvailability': _lastAvailability,
          'availabilitySource': 'driverStatus',
          'lastConnectedAt': ServerValue.timestamp,
          'lastSeenAt': ServerValue.timestamp,
          'updatedAt': ServerValue.timestamp,
        },
      );
      return;
    }

    _logger.debug(
      'RTDB desligado para $driverId. onDisconnect ficará responsável por offline em app kill.',
      driverId: driverId,
    );
  }

  Future<void> _disposeCurrentSession({required bool markOffline}) async {
    final activeDriverId = _activeDriverId;
    _sessionGeneration += 1;
    await _connectionSubscription?.cancel();
    _connectionSubscription = null;
    await _drainPendingConnectionUpdates();

    if (activeDriverId == null) {
      _lastAvailability = false;
      return;
    }

    final path = driverPresenceRealtimePath(activeDriverId);
    if (markOffline) {
      await _realtimeDbService.updateValue(
        path: path,
        value: {
          'state': 'offline',
          'isConnected': false,
          'operationalAvailability': false,
          'availabilitySource': 'driverStatus',
          'lastDisconnectedAt': ServerValue.timestamp,
          'updatedAt': ServerValue.timestamp,
        },
      );
      await _realtimeDbService.cancelOnDisconnect(path: path);
    }

    _activeDriverId = null;
    _lastAvailability = false;
  }

  void _trackConnectionUpdate(Future<void> operation) {
    final guardedOperation = operation.catchError((
      Object error,
      StackTrace stackTrace,
    ) {
      _logger.error(
        'Falha ao processar atualização de ligação RTDB.',
        error: error,
        stackTrace: stackTrace,
        driverId: _activeDriverId,
      );
    });
    _pendingConnectionUpdates.add(guardedOperation);
    unawaited(
      guardedOperation.whenComplete(() {
        _pendingConnectionUpdates.remove(guardedOperation);
      }),
    );
  }

  Future<void> _drainPendingConnectionUpdates() async {
    if (_pendingConnectionUpdates.isEmpty) {
      return;
    }
    _logger.debug(
      'A aguardar ${_pendingConnectionUpdates.length} atualizações RTDB pendentes.',
      driverId: _activeDriverId,
    );
    await Future.wait(_pendingConnectionUpdates.toList(), eagerError: false);
  }

  bool _isActiveSession({
    required String driverId,
    int? sessionGeneration,
  }) {
    if (_activeDriverId != driverId) {
      return false;
    }
    if (sessionGeneration != null && _sessionGeneration != sessionGeneration) {
      return false;
    }
    return true;
  }
}
