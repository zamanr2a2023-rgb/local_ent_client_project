import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app.dart';
import '../../config/app_config.dart';
import '../../config/app_config_provider.dart';
import '../../config/environment_config.dart';
import '../../di/provider_overrides.dart';
import '../../../core/data/firebase/firebase_app_check_initializer.dart';
import '../../../core/data/firebase/firebase_app_initializer.dart';
import '../../../core/data/firebase/firebase_messaging_background_handler.dart';
import '../../../core/data/firebase/firebase_runtime_configurator.dart';
import '../../../core/data/firebase/providers/firebase_messaging_initializer_provider.dart';
import '../../../core/services/currency_formatter.dart';
import '../../../core/services/providers/analytics_service_provider.dart';
import '../../../core/services/providers/crash_reporting_service_provider.dart';
import '../../../core/services/providers/local_notification_service_provider.dart';
import '../../../core/services/providers/display_currency_preferences_service_provider.dart';
import 'app_telemetry_bootstrap.dart';

class LocalTransportAppBootstrap {
  const LocalTransportAppBootstrap({
    FirebaseAppInitializer firebaseAppInitializer =
        const FirebaseAppInitializer(),
    FirebaseAppCheckInitializer firebaseAppCheckInitializer =
        const FirebaseAppCheckInitializer(),
    FirebaseRuntimeConfigurator firebaseRuntimeConfigurator =
        const FirebaseRuntimeConfigurator(),
  }) : _firebaseAppInitializer = firebaseAppInitializer,
       _firebaseAppCheckInitializer = firebaseAppCheckInitializer,
       _firebaseRuntimeConfigurator = firebaseRuntimeConfigurator;

  final FirebaseAppInitializer _firebaseAppInitializer;
  final FirebaseAppCheckInitializer _firebaseAppCheckInitializer;
  final FirebaseRuntimeConfigurator _firebaseRuntimeConfigurator;

  Future<ProviderContainer> initialize({
    AppConfig? appConfig,
    List<Override> overrides = const <Override>[],
  }) async {
    WidgetsFlutterBinding.ensureInitialized();
    await EnvironmentConfig.initialize();
    debugPrint('Local Transport app starting');
    debugPrint('Ambiente ativo: ${EnvironmentConfig.flavorName}.');
    if (EnvironmentConfig.googleMapsApiKey.isEmpty) {
      debugPrint(
        'Chave Google Maps não configurada para ${EnvironmentConfig.flavorName}.',
      );
    }
    final resolvedAppConfig = appConfig ?? AppConfig.fromEnvironment();
    await SystemChrome.setPreferredOrientations(<DeviceOrientation>[
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);

    if (resolvedAppConfig.enableFirebase) {
      await _firebaseAppInitializer.initialize(appConfig: resolvedAppConfig);
      await _firebaseRuntimeConfigurator.configure(
        appConfig: resolvedAppConfig,
      );
    }

    if (resolvedAppConfig.enableAppCheck) {
      await _firebaseAppCheckInitializer.initialize();
    }

    if (resolvedAppConfig.registerBackgroundMessageHandler) {
      registerFirebaseMessagingBackgroundHandler();
    }

    final container = ProviderContainer(
      overrides: <Override>[
        appConfigProvider.overrideWithValue(resolvedAppConfig),
        ...buildProviderOverrides(),
        ...overrides,
      ],
    );

    if (resolvedAppConfig.enableTelemetry) {
      final telemetryBootstrap = AppTelemetryBootstrap(
        analyticsService: container.read(analyticsServiceProvider),
        crashReportingService: container.read(crashReportingServiceProvider),
      );
      await telemetryBootstrap.initialize();
      if (resolvedAppConfig.installGlobalErrorHandlers) {
        telemetryBootstrap.installGlobalErrorHandlers();
      }
    }

    if (resolvedAppConfig.enableDisplayCurrencyInitialization) {
      await _initializeDisplayCurrency(container);
    }

    if (resolvedAppConfig.enableMessaging) {
      unawaited(_initializeMessaging(container));
    }

    return container;
  }

  Widget buildApp({required ProviderContainer container}) {
    return UncontrolledProviderScope(
      container: container,
      child: const LocalTransportApp(),
    );
  }

  Future<void> run({
    AppConfig? appConfig,
    List<Override> overrides = const <Override>[],
  }) async {
    final startupCompleter = Completer<void>();
    ProviderContainer? container;

    runZonedGuarded(
      () {
        unawaited(
          _startApplication(
            appConfig: appConfig,
            overrides: overrides,
            onContainerReady: (value) {
              container = value;
            },
            startupCompleter: startupCompleter,
          ),
        );
      },
      (error, stackTrace) {
        final resolvedContainer = container;
        if (resolvedContainer == null) {
          debugPrint(
            'LocalTransportAppBootstrap: erro fatal antes da inicialização do container: $error',
          );
          debugPrintStack(stackTrace: stackTrace);
        } else {
          unawaited(
            resolvedContainer
                .read(crashReportingServiceProvider)
                .recordError(
                  error,
                  stackTrace,
                  reason: 'runZonedGuarded',
                  fatal: true,
                ),
          );
        }
        if (!startupCompleter.isCompleted) {
          startupCompleter.completeError(error, stackTrace);
        }
      },
    );

    await startupCompleter.future;
  }

  Future<void> _startApplication({
    required AppConfig? appConfig,
    required List<Override> overrides,
    required void Function(ProviderContainer container) onContainerReady,
    required Completer<void> startupCompleter,
  }) async {
    final container = await initialize(
      appConfig: appConfig,
      overrides: overrides,
    );
    onContainerReady(container);
    runApp(buildApp(container: container));
    if (!startupCompleter.isCompleted) {
      startupCompleter.complete();
    }
  }

  Future<void> _initializeMessaging(ProviderContainer container) async {
    final crashReportingService = container.read(crashReportingServiceProvider);
    try {
      await container.read(localNotificationServiceProvider).initialize();
      await container.read(firebaseMessagingInitializerProvider).initialize();
    } catch (error, stackTrace) {
      debugPrint('Falha ao configurar notificações: $error');
      debugPrintStack(stackTrace: stackTrace);
      await crashReportingService.recordError(
        error,
        stackTrace,
        reason: 'initializeMessaging',
      );
    }
  }

  Future<void> _initializeDisplayCurrency(ProviderContainer container) async {
    final crashReportingService = container.read(crashReportingServiceProvider);
    try {
      final currency = await container
          .read(displayCurrencyPreferencesServiceProvider)
          .read();
      CurrencyFormatter.setDisplayCurrency(currency);
    } catch (error, stackTrace) {
      debugPrint('Falha ao carregar moeda de visualização: $error');
      debugPrintStack(stackTrace: stackTrace);
      await crashReportingService.recordError(
        error,
        stackTrace,
        reason: 'initializeDisplayCurrency',
      );
    }
  }
}
