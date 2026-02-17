import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';

enum AppLogLevel { debug, info, warn, error }

class AppLogger {
  const AppLogger(this.scope);

  final String scope;

  static const _releaseDebugEnabled = bool.fromEnvironment(
    'APP_LOG_RELEASE_DEBUG',
    defaultValue: false,
  );
  static const _levelOverride = String.fromEnvironment(
    'APP_LOG_LEVEL',
    defaultValue: '',
  );

  void debug(
    String message, {
    String? tripId,
    String? driverId,
    String? requestId,
    Object? error,
    StackTrace? stackTrace,
  }) {
    _log(
      level: AppLogLevel.debug,
      message: message,
      tripId: tripId,
      driverId: driverId,
      requestId: requestId,
      error: error,
      stackTrace: stackTrace,
    );
  }

  void debugSampled(
    String message, {
    required String sampleKey,
    double sampleRate = 0.2,
    Duration sampleWindow = const Duration(seconds: 30),
    String? tripId,
    String? driverId,
    String? requestId,
  }) {
    if (!_shouldSample(
      sampleKey: sampleKey,
      sampleRate: sampleRate,
      sampleWindow: sampleWindow,
    )) {
      return;
    }
    debug(
      message,
      tripId: tripId,
      driverId: driverId,
      requestId: requestId,
    );
  }

  void info(
    String message, {
    String? tripId,
    String? driverId,
    String? requestId,
    Object? error,
    StackTrace? stackTrace,
  }) {
    _log(
      level: AppLogLevel.info,
      message: message,
      tripId: tripId,
      driverId: driverId,
      requestId: requestId,
      error: error,
      stackTrace: stackTrace,
    );
  }

  void warn(
    String message, {
    String? tripId,
    String? driverId,
    String? requestId,
    Object? error,
    StackTrace? stackTrace,
  }) {
    _log(
      level: AppLogLevel.warn,
      message: message,
      tripId: tripId,
      driverId: driverId,
      requestId: requestId,
      error: error,
      stackTrace: stackTrace,
    );
  }

  void error(
    String message, {
    String? tripId,
    String? driverId,
    String? requestId,
    Object? error,
    StackTrace? stackTrace,
  }) {
    _log(
      level: AppLogLevel.error,
      message: message,
      tripId: tripId,
      driverId: driverId,
      requestId: requestId,
      error: error,
      stackTrace: stackTrace,
    );
  }

  void _log({
    required AppLogLevel level,
    required String message,
    String? tripId,
    String? driverId,
    String? requestId,
    Object? error,
    StackTrace? stackTrace,
  }) {
    if (!_isEnabled(level)) {
      return;
    }
    developer.log(
      _buildMessage(
        message: message,
        tripId: tripId,
        driverId: driverId,
        requestId: requestId,
      ),
      name: scope,
      level: _toDeveloperLevel(level),
      error: error,
      stackTrace: stackTrace,
    );
  }

  bool _isEnabled(AppLogLevel level) {
    if (level == AppLogLevel.debug && kReleaseMode && !_releaseDebugEnabled) {
      return false;
    }
    return level.index >= _effectiveMinimumLevel.index;
  }

  AppLogLevel get _effectiveMinimumLevel {
    final override = _parseLevel(_levelOverride);
    if (override != null) {
      return override;
    }
    if (kReleaseMode) {
      return AppLogLevel.info;
    }
    return AppLogLevel.debug;
  }

  AppLogLevel? _parseLevel(String rawLevel) {
    switch (rawLevel.trim().toLowerCase()) {
      case 'debug':
        return AppLogLevel.debug;
      case 'info':
        return AppLogLevel.info;
      case 'warn':
      case 'warning':
        return AppLogLevel.warn;
      case 'error':
        return AppLogLevel.error;
      default:
        return null;
    }
  }

  int _toDeveloperLevel(AppLogLevel level) {
    switch (level) {
      case AppLogLevel.debug:
        return 500;
      case AppLogLevel.info:
        return 800;
      case AppLogLevel.warn:
        return 900;
      case AppLogLevel.error:
        return 1000;
    }
  }

  bool _shouldSample({
    required String sampleKey,
    required double sampleRate,
    required Duration sampleWindow,
  }) {
    if (sampleRate <= 0) {
      return false;
    }
    if (sampleRate >= 1) {
      return true;
    }
    final normalizedWindowMs = sampleWindow.inMilliseconds <= 0
        ? 30 * 1000
        : sampleWindow.inMilliseconds;
    final bucket = DateTime.now().millisecondsSinceEpoch ~/ normalizedWindowMs;
    final hash = Object.hash(scope, sampleKey, bucket) & 0x7fffffff;
    final normalized = (hash % 10000) / 10000;
    return normalized < sampleRate;
  }

  String _buildMessage({
    required String message,
    String? tripId,
    String? driverId,
    String? requestId,
  }) {
    final fields = <String>[
      if (tripId != null && tripId.isNotEmpty) 'tripId=$tripId',
      if (driverId != null && driverId.isNotEmpty) 'driverId=$driverId',
      if (requestId != null && requestId.isNotEmpty) 'requestId=$requestId',
    ];
    if (fields.isEmpty) {
      return message;
    }
    return '$message | ${fields.join(' ')}';
  }
}
