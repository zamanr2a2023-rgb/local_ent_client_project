import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/logging/app_logger.dart';
import '../../../core/services/analytics_service.dart';
import '../../../core/services/crash_reporting_service.dart';

class AppTelemetryBootstrap {
  AppTelemetryBootstrap({
    required AnalyticsService analyticsService,
    required CrashReportingService crashReportingService,
  }) : _analyticsService = analyticsService,
       _crashReportingService = crashReportingService;

  final AnalyticsService _analyticsService;
  final CrashReportingService _crashReportingService;
  final AppLogger _logger = const AppLogger('AppTelemetryBootstrap');

  Future<void> initialize() async {
    _logger.info('A iniciar telemetria da aplicação.');
    await _analyticsService.initialize();
    await _crashReportingService.initialize();
    await _crashReportingService.log(
      'Bootstrap de telemetria concluído.',
    );
    _logger.info('Telemetria da aplicação pronta.');
  }

  void installGlobalErrorHandlers() {
    FlutterError.onError = (details) {
      FlutterError.presentError(details);
      unawaited(_crashReportingService.recordFlutterFatalError(details));
    };

    PlatformDispatcher.instance.onError = (error, stackTrace) {
      unawaited(
        _crashReportingService.recordError(
          error,
          stackTrace,
          reason: 'PlatformDispatcher.onError',
          fatal: true,
        ),
      );
      return true;
    };

    _logger.info('Handlers globais de erro instalados.');
  }
}
