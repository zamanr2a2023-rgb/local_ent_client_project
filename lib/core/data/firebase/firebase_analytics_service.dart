import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';

import '../../logging/app_logger.dart';
import '../../services/analytics_service.dart';

class FirebaseAnalyticsService implements AnalyticsService {
  FirebaseAnalyticsService({
    required FirebaseAnalytics analytics,
    required String flavorName,
  }) : _analytics = analytics,
       _flavorName = flavorName;

  final FirebaseAnalytics _analytics;
  final String _flavorName;
  final AppLogger _logger = const AppLogger('FirebaseAnalyticsService');

  @override
  Future<void> initialize() async {
    await _runSafely(
      action: 'inicializar Analytics',
      operation: () async {
        final enabled = !kDebugMode;
        await _analytics.setAnalyticsCollectionEnabled(enabled);
        await _analytics.setUserProperty(
          name: 'environment',
          value: _flavorName,
        );
        _logger.info(
          'Analytics inicializado.',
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
    await _runSafely(
      action: 'associar utilizador no Analytics',
      operation: () async {
        await _analytics.setUserId(id: userId);
        await _analytics.setUserProperty(name: 'role', value: userRole);
      },
    );
  }

  @override
  Future<void> clearUser() async {
    await _runSafely(
      action: 'limpar utilizador do Analytics',
      operation: () async {
        await _analytics.setUserId(id: null);
        await _analytics.setUserProperty(name: 'role', value: null);
      },
    );
  }

  @override
  Future<void> logLogin({
    required String method,
  }) async {
    await _runSafely(
      action: 'registar login no Analytics',
      operation: () async {
        await _analytics.logLogin(loginMethod: method);
      },
    );
  }

  @override
  Future<void> logLogout() async {
    await _runSafely(
      action: 'registar logout no Analytics',
      operation: () async {
        await _analytics.logEvent(
          name: 'app_logout',
          parameters: <String, Object>{
            'environment': _flavorName,
          },
        );
      },
    );
  }

  @override
  Future<void> logScreenView({
    required String screenName,
    String? screenClass,
  }) async {
    await _runSafely(
      action: 'registar screen view no Analytics',
      operation: () async {
        await _analytics.logScreenView(
          screenName: screenName,
          screenClass: screenClass,
        );
      },
    );
  }

  Future<void> _runSafely({
    required String action,
    required Future<void> Function() operation,
  }) async {
    try {
      await operation();
    } catch (error, stackTrace) {
      _logger.warn(
        'Falha ao $action.',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }
}
