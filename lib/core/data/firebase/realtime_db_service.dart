import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';

import 'realtime_db_write_exception.dart';

typedef RealtimeDbAuthRecoveryHandler = Future<bool> Function();
typedef RealtimeDbPermissionDeniedChecker =
    bool Function(FirebaseException error);
typedef RealtimeDbCurrentUserIdReader = String? Function();
typedef RealtimeDbConnectionRestarter = Future<void> Function();
typedef RealtimeDbPersistentPermissionDeniedHandler = Future<void> Function();
typedef RealtimeDbPermissionDeniedExceptionBuilder =
    RealtimeDbPermissionDeniedException Function({
      required String action,
      required String path,
    });

class RealtimeDbService {
  RealtimeDbService(
    this._database, {
    RealtimeDbAuthRecoveryHandler? authRecoveryHandler,
    RealtimeDbCurrentUserIdReader? currentUserIdReader,
    RealtimeDbPersistentPermissionDeniedHandler?
    persistentPermissionDeniedHandler,
  }) : _authRecoveryHandler = authRecoveryHandler,
       _currentUserIdReader = currentUserIdReader,
       _persistentPermissionDeniedHandler = persistentPermissionDeniedHandler;

  final FirebaseDatabase _database;
  final RealtimeDbAuthRecoveryHandler? _authRecoveryHandler;
  final RealtimeDbCurrentUserIdReader? _currentUserIdReader;
  final RealtimeDbPersistentPermissionDeniedHandler?
  _persistentPermissionDeniedHandler;

  Stream<bool> watchConnectionState() {
    const path = '/.info/connected';
    debugPrint('RealtimeDbService: a observar ligação em $path.');
    return _database.ref(path).onValue.map((event) {
      return event.snapshot.value as bool? ?? false;
    }).distinct();
  }

  Stream<Map<String, dynamic>?> streamDriverLocation(String driverId) {
    final path = '/driverLocations/$driverId';
    debugPrint(
      'RealtimeDbService: a subscrever localização do condutor em $path.',
    );
    return _database.ref(path).onValue.map((event) {
      final value = event.snapshot.value;
      if (value is Map<Object?, Object?>) {
        return value.map(
          (key, entryValue) => MapEntry(key.toString(), entryValue),
        );
      }
      return null;
    });
  }

  Future<void> setValue({
    required String path,
    required Map<String, dynamic> value,
  }) async {
    debugPrint('RealtimeDbService: a gravar dados em $path.');
    await _runWriteWithRecovery(
      action: 'set',
      path: path,
      operation: () => _database.ref(path).set(value),
    );
  }

  Future<void> updateValue({
    required String path,
    required Map<String, Object?> value,
  }) async {
    debugPrint('RealtimeDbService: a atualizar dados em $path.');
    await _runWriteWithRecovery(
      action: 'update',
      path: path,
      operation: () => _database.ref(path).update(value),
    );
  }

  Future<void> setOnDisconnect({
    required String path,
    required Map<String, Object?> value,
  }) async {
    debugPrint('RealtimeDbService: a configurar onDisconnect em $path.');
    await _runWriteWithRecovery(
      action: 'onDisconnect.update',
      path: path,
      operation: () => _database.ref(path).onDisconnect().update(value),
    );
  }

  Future<void> cancelOnDisconnect({required String path}) async {
    debugPrint('RealtimeDbService: a cancelar onDisconnect em $path.');
    await _runWriteWithRecovery(
      action: 'onDisconnect.cancel',
      path: path,
      operation: () => _database.ref(path).onDisconnect().cancel(),
    );
  }

  Future<void> clearValue({required String path}) async {
    debugPrint('RealtimeDbService: a remover dados em $path.');
    await _runWriteWithRecovery(
      action: 'remove',
      path: path,
      operation: () => _database.ref(path).remove(),
    );
  }

  Future<Map<String, dynamic>?> fetchValue(String path) async {
    debugPrint('RealtimeDbService: a obter dados em $path.');
    final snapshot = await _database.ref(path).get();
    final value = snapshot.value;
    if (value is Map<Object?, Object?>) {
      return value.map(
        (key, entryValue) => MapEntry(key.toString(), entryValue),
      );
    }
    return null;
  }

  Future<void> _runWriteWithRecovery({
    required String action,
    required String path,
    required Future<void> Function() operation,
  }) async {
    await runRealtimeDbWriteWithRecovery(
      action: action,
      path: path,
      operation: operation,
      recoverAuthentication: _recoverAuthentication,
      isPermissionDenied: _isPermissionDenied,
      restartConnection: () async {
        await _database.goOffline();
        await _database.goOnline();
      },
      buildPermissionDeniedException: _buildPermissionDeniedException,
      handlePersistentPermissionDenied: _handlePersistentPermissionDenied,
    );
  }

  bool _isPermissionDenied(FirebaseException error) {
    return error.plugin == 'firebase_database' &&
        error.code == 'permission-denied';
  }

  Future<bool> _recoverAuthentication() async {
    final handler = _authRecoveryHandler;
    if (handler == null) {
      return false;
    }
    try {
      return await handler();
    } catch (error, stackTrace) {
      debugPrint(
        'RealtimeDbService: erro ao recuperar autenticação: $error',
      );
      debugPrintStack(stackTrace: stackTrace);
      return false;
    }
  }

  RealtimeDbPermissionDeniedException _buildPermissionDeniedException({
    required String action,
    required String path,
  }) {
    final normalizedPath = path.startsWith('/') ? path.substring(1) : path;
    final segments = normalizedPath.split('/');
    final targetUserId = switch (segments) {
      ['driverLocations', final driverId, ...] => driverId,
      ['driverPresence', final driverId, ...] => driverId,
      _ => null,
    };
    return RealtimeDbPermissionDeniedException(
      action: action,
      path: path,
      currentAuthenticatedUid: _currentUserIdReader?.call(),
      targetUserId: targetUserId,
    );
  }

  Future<void> _handlePersistentPermissionDenied() async {
    final handler = _persistentPermissionDeniedHandler;
    if (handler == null) {
      return;
    }
    try {
      await handler();
    } catch (error, stackTrace) {
      debugPrint(
        'RealtimeDbService: erro ao terminar sessão após permission-denied persistente: $error',
      );
      debugPrintStack(stackTrace: stackTrace);
    }
  }
}

@visibleForTesting
Future<void> runRealtimeDbWriteWithRecovery({
  required String action,
  required String path,
  required Future<void> Function() operation,
  required RealtimeDbAuthRecoveryHandler recoverAuthentication,
  required RealtimeDbPermissionDeniedChecker isPermissionDenied,
  RealtimeDbConnectionRestarter? restartConnection,
  RealtimeDbPermissionDeniedExceptionBuilder? buildPermissionDeniedException,
  RealtimeDbPersistentPermissionDeniedHandler? handlePersistentPermissionDenied,
}) async {
  try {
    await operation();
  } on FirebaseException catch (error) {
    if (!isPermissionDenied(error)) {
      rethrow;
    }
    debugPrint(
      'RealtimeDbService: $action recebeu permission-denied em $path. '
      'A tentar recuperar autenticação.',
    );
    final recovered = await recoverAuthentication();
    if (!recovered) {
      debugPrint(
        'RealtimeDbService: recuperação de autenticação falhou para $action '
        'em $path.',
      );
      if (buildPermissionDeniedException != null) {
        throw buildPermissionDeniedException(action: action, path: path);
      }
      rethrow;
    }
    debugPrint(
      'RealtimeDbService: autenticação recuperada. A repetir $action em $path.',
    );
    if (restartConnection != null) {
      await restartConnection();
    }
    try {
      await operation();
    } on FirebaseException catch (retryError) {
      if (isPermissionDenied(retryError)) {
        final permissionDeniedException =
            buildPermissionDeniedException != null
                ? buildPermissionDeniedException(action: action, path: path)
                : null;
        if (handlePersistentPermissionDenied != null) {
          await handlePersistentPermissionDenied();
        }
        if (permissionDeniedException != null) {
          throw permissionDeniedException;
        }
      }
      rethrow;
    }
  }
}
