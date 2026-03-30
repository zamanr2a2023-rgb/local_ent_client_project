import 'package:flutter/foundation.dart';

class FirebaseEmulatorConfig {
  const FirebaseEmulatorConfig({
    required this.projectId,
    required this.host,
    this.authPort = 9099,
    this.firestorePort = 8080,
    this.realtimeDatabasePort = 9000,
    this.functionsPort = 5001,
    this.storagePort = 9199,
  });

  factory FirebaseEmulatorConfig.fromEnvironment({
    required String projectId,
    String host = '',
    int authPort = 9099,
    int firestorePort = 8080,
    int realtimeDatabasePort = 9000,
    int functionsPort = 5001,
    int storagePort = 9199,
  }) {
    final resolvedHost = host.trim().isEmpty
        ? _defaultHostForPlatform()
        : host.trim();
    return FirebaseEmulatorConfig(
      projectId: projectId,
      host: resolvedHost,
      authPort: authPort,
      firestorePort: firestorePort,
      realtimeDatabasePort: realtimeDatabasePort,
      functionsPort: functionsPort,
      storagePort: storagePort,
    );
  }

  final String projectId;
  final String host;
  final int authPort;
  final int firestorePort;
  final int realtimeDatabasePort;
  final int functionsPort;
  final int storagePort;

  String get realtimeDatabaseNamespace => '$projectId-default-rtdb';

  String get realtimeDatabaseUrl =>
      'http://$host:$realtimeDatabasePort?ns=$realtimeDatabaseNamespace';

  String get storageBucket => '$projectId.firebasestorage.app';

  static String _defaultHostForPlatform() {
    if (kIsWeb) {
      return '127.0.0.1';
    }
    return defaultTargetPlatform == TargetPlatform.android
        ? '10.0.2.2'
        : '127.0.0.1';
  }
}
