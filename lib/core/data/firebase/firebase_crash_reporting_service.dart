import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

import '../../logging/app_logger.dart';
import '../../services/crash_reporting_service.dart';

class FirebaseCrashReportingService implements CrashReportingService {
  FirebaseCrashReportingService({
    required FirebaseCrashlytics crashlytics,
    required String flavorName,
  }) : _crashlytics = crashlytics,
       _flavorName = flavorName;

  final FirebaseCrashlytics _crashlytics;
  final String _flavorName;
  final AppLogger _logger = const AppLogger('FirebaseCrashReportingService');
  bool _isInitialized = false;
  bool _isCollectionEnabled = false;

  bool get _isSupported => !kIsWeb;
  bool get _shouldSendEvents =>
      _isSupported && _isInitialized && _isCollectionEnabled;

  @override
  Future<void> initialize() async {
    if (!_isSupported) {
      _logger.info(
        'Crashlytics indisponível nesta plataforma; inicialização ignorada.',
      );
      return;
    }
    final enabled = !kDebugMode;
    _isInitialized = true;
    _isCollectionEnabled = enabled;
    if (!enabled) {
      _logger.info(
        'Crashlytics desativado para $_flavorName ($_buildMode).',
        requestId: _flavorName,
      );
      return;
    }
    await _runSafely(
      action: 'inicializar Crashlytics',
      operation: () async {
        await _crashlytics.setCrashlyticsCollectionEnabled(enabled);
        await _crashlytics.setCustomKey('environment', _flavorName);
        await _crashlytics.setCustomKey('build_mode', _buildMode);
        await _crashlytics.setCustomKey('crashlytics_enabled', enabled);
        await _crashlytics.log(
          'Crashlytics inicializado para $_flavorName ($_buildMode).',
        );
        _logger.info(
          'Crashlytics inicializado.',
          requestId: _flavorName,
        );
      },
    );
  }

  @override
  Future<void> setUser({
    required String userId,
    required String userRole,
  }) async {
    if (!_shouldSendEvents) {
      return;
    }
    await _runSafely(
      action: 'associar utilizador no Crashlytics',
      operation: () async {
        await _crashlytics.setUserIdentifier(userId);
        await _crashlytics.setCustomKey('auth_role', userRole);
      },
    );
  }

  @override
  Future<void> clearUser() async {
    if (!_shouldSendEvents) {
      return;
    }
    await _runSafely(
      action: 'limpar utilizador do Crashlytics',
      operation: () async {
        await _crashlytics.setUserIdentifier('');
        await _crashlytics.setCustomKey('auth_role', 'anonymous');
      },
    );
  }

  @override
  Future<void> setCustomKey(
    String key,
    Object value,
  ) async {
    if (!_shouldSendEvents) {
      return;
    }
    await _runSafely(
      action: 'definir custom key no Crashlytics',
      operation: () async {
        await _crashlytics.setCustomKey(key, value);
      },
    );
  }

  @override
  Future<void> log(String message) async {
    if (!_shouldSendEvents) {
      return;
    }
    await _runSafely(
      action: 'registar log no Crashlytics',
      operation: () async {
        await _crashlytics.log(message);
      },
    );
  }

  @override
  Future<void> recordFlutterFatalError(FlutterErrorDetails details) async {
    if (!_shouldSendEvents) {
      return;
    }
    await _runSafely(
      action: 'registar erro fatal Flutter no Crashlytics',
      operation: () async {
        await _crashlytics.recordFlutterFatalError(details);
      },
    );
  }

  @override
  Future<void> recordFlutterError(FlutterErrorDetails details) async {
    if (!_shouldSendEvents) {
      return;
    }
    await _runSafely(
      action: 'registar erro Flutter no Crashlytics',
      operation: () async {
        await _crashlytics.recordFlutterError(details);
      },
    );
  }

  @override
  Future<void> recordError(
    Object error,
    StackTrace stackTrace, {
    String? reason,
    bool fatal = false,
  }) async {
    if (!_shouldSendEvents) {
      return;
    }
    await _runSafely(
      action: 'registar erro no Crashlytics',
      operation: () async {
        await _crashlytics.recordError(
          error,
          stackTrace,
          reason: reason,
          fatal: fatal,
        );
      },
    );
  }

  String get _buildMode {
    if (kReleaseMode) {
      return 'release';
    }
    if (kProfileMode) {
      return 'profile';
    }
    return 'debug';
  }

  Future<void> _runSafely({
    required String action,
    required Future<void> Function() operation,
  }) async {
    try {
      await operation();
    } catch (error, stackTrace) {
      _isCollectionEnabled = false;
      _logger.warn(
        'Falha ao $action.',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }
}
