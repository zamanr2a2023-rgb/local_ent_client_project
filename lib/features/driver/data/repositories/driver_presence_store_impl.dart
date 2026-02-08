import 'dart:async';
import 'dart:developer' as developer;

import 'package:firebase_database/firebase_database.dart';

import '../../../../core/data/firebase/realtime_db_service.dart';
import '../../../../core/data/paths/driver_presence_realtime_path.dart';
import '../../domain/repositories/driver_presence_store.dart';

class DriverPresenceStoreImpl implements DriverPresenceStore {
  DriverPresenceStoreImpl(this._realtimeDbService);

  final RealtimeDbService _realtimeDbService;

  StreamSubscription<bool>? _connectionSubscription;
  String? _activeDriverId;
  bool _lastAvailability = false;

  @override
  Future<void> startSession({
    required String driverId,
    required bool isAvailable,
  }) async {
    if (_activeDriverId == driverId && _connectionSubscription != null) {
      developer.log(
        'Sessão de presença já ativa para $driverId. A sincronizar disponibilidade.',
        name: 'DriverPresenceStoreImpl',
      );
      await syncAvailability(driverId: driverId, isAvailable: isAvailable);
      return;
    }

    await _disposeCurrentSession(markOffline: false);

    _activeDriverId = driverId;
    _lastAvailability = isAvailable;
    developer.log(
      'A iniciar sessão de presença do condutor $driverId.',
      name: 'DriverPresenceStoreImpl',
    );

    _connectionSubscription = _realtimeDbService.watchConnectionState().listen((
      isConnected,
    ) {
      unawaited(
        _handleConnectionUpdate(driverId: driverId, isConnected: isConnected),
      );
    });
  }

  @override
  Future<void> syncAvailability({
    required String driverId,
    required bool isAvailable,
  }) async {
    _lastAvailability = isAvailable;
    final path = driverPresenceRealtimePath(driverId);
    developer.log(
      'A sincronizar disponibilidade operacional para $driverId: $isAvailable.',
      name: 'DriverPresenceStoreImpl',
    );
    await _realtimeDbService.updateValue(
      path: path,
      value: {
        'operationalAvailability': isAvailable,
        'availabilitySource': 'driverStatus',
        'updatedAt': ServerValue.timestamp,
      },
    );
  }

  @override
  Future<void> updateHeartbeat(String driverId) async {
    final path = driverPresenceRealtimePath(driverId);
    developer.log(
      'Heartbeat de presença recebido para $driverId.',
      name: 'DriverPresenceStoreImpl',
    );
    await _realtimeDbService.updateValue(
      path: path,
      value: {
        'lastHeartbeatAt': ServerValue.timestamp,
        'lastSeenAt': ServerValue.timestamp,
        'updatedAt': ServerValue.timestamp,
      },
    );
  }

  @override
  Future<void> stopSession(String driverId) async {
    developer.log(
      'A terminar sessão de presença do condutor $driverId.',
      name: 'DriverPresenceStoreImpl',
    );
    await _disposeCurrentSession(markOffline: true);
  }

  Future<void> _handleConnectionUpdate({
    required String driverId,
    required bool isConnected,
  }) async {
    final path = driverPresenceRealtimePath(driverId);
    if (isConnected) {
      developer.log(
        'RTDB ligado para $driverId. A configurar presença online e onDisconnect.',
        name: 'DriverPresenceStoreImpl',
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

    developer.log(
      'RTDB desligado para $driverId. onDisconnect ficará responsável por offline em app kill.',
      name: 'DriverPresenceStoreImpl',
    );
  }

  Future<void> _disposeCurrentSession({required bool markOffline}) async {
    final activeDriverId = _activeDriverId;
    await _connectionSubscription?.cancel();
    _connectionSubscription = null;

    if (activeDriverId == null) {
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
}
