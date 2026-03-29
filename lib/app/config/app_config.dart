import 'firebase_emulator_config.dart';
import 'firebase_runtime_mode.dart';
import 'environment_config.dart';

class AppConfig {
  const AppConfig({
    this.useMockData = true,
    this.enableFirebase = true,
    this.enableAppCheck = true,
    this.enableMessaging = true,
    this.enableTelemetry = true,
    this.enableDisplayCurrencyInitialization = true,
    this.installGlobalErrorHandlers = true,
    this.registerBackgroundMessageHandler = true,
    this.firebaseRuntimeMode = FirebaseRuntimeMode.live,
    this.firebaseEmulatorConfig,
    this.disableFirestorePersistence = false,
    this.firebaseProjectIdOverride,
  });

  /// Single switch point for selecting mock vs. backend repositories.
  final bool useMockData;

  final bool enableFirebase;
  final bool enableAppCheck;
  final bool enableMessaging;
  final bool enableTelemetry;
  final bool enableDisplayCurrencyInitialization;
  final bool installGlobalErrorHandlers;
  final bool registerBackgroundMessageHandler;
  final FirebaseRuntimeMode firebaseRuntimeMode;
  final FirebaseEmulatorConfig? firebaseEmulatorConfig;
  final bool disableFirestorePersistence;
  final String? firebaseProjectIdOverride;

  bool get useFirebaseEmulators =>
      firebaseRuntimeMode == FirebaseRuntimeMode.emulator &&
      firebaseEmulatorConfig != null;

  factory AppConfig.fromEnvironment() {
    final useFirebaseEmulators = EnvironmentConfig.useFirebaseEmulators;
    final emulatorConfig = useFirebaseEmulators
        ? FirebaseEmulatorConfig.fromEnvironment(
            projectId: EnvironmentConfig.firebaseEmulatorProjectId,
            host: EnvironmentConfig.firebaseEmulatorHost,
            authPort: EnvironmentConfig.firebaseAuthEmulatorPort,
            firestorePort: EnvironmentConfig.firestoreEmulatorPort,
            realtimeDatabasePort:
                EnvironmentConfig.realtimeDatabaseEmulatorPort,
            functionsPort: EnvironmentConfig.functionsEmulatorPort,
            storagePort: EnvironmentConfig.storageEmulatorPort,
          )
        : null;
    return AppConfig(
      enableAppCheck: !EnvironmentConfig.skipFirebaseAppCheck,
      enableMessaging: !EnvironmentConfig.skipFirebaseMessagingInitialization,
      enableTelemetry: !EnvironmentConfig.skipAppTelemetry,
      firebaseRuntimeMode: useFirebaseEmulators
          ? FirebaseRuntimeMode.emulator
          : FirebaseRuntimeMode.live,
      firebaseEmulatorConfig: emulatorConfig,
      disableFirestorePersistence:
          useFirebaseEmulators || EnvironmentConfig.disableFirestorePersistence,
      firebaseProjectIdOverride: emulatorConfig?.projectId,
    );
  }

  factory AppConfig.mockedTest() {
    return const AppConfig(
      enableFirebase: false,
      enableAppCheck: false,
      enableMessaging: false,
      enableTelemetry: false,
      enableDisplayCurrencyInitialization: false,
      installGlobalErrorHandlers: false,
      registerBackgroundMessageHandler: false,
    );
  }

  factory AppConfig.emulatorTest({
    String projectId = 'demo-local-transport',
    String host = '',
  }) {
    final emulatorConfig = FirebaseEmulatorConfig.fromEnvironment(
      projectId: projectId,
      host: host,
    );
    return AppConfig(
      enableAppCheck: false,
      enableMessaging: false,
      enableTelemetry: false,
      enableDisplayCurrencyInitialization: false,
      installGlobalErrorHandlers: false,
      registerBackgroundMessageHandler: false,
      firebaseRuntimeMode: FirebaseRuntimeMode.emulator,
      firebaseEmulatorConfig: emulatorConfig,
      disableFirestorePersistence: true,
      firebaseProjectIdOverride: emulatorConfig.projectId,
    );
  }
}
