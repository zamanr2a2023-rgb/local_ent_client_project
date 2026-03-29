import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../../../app/config/app_config.dart';
import '../../../app/config/environment_config.dart';
import '../../../firebase_options.dart';

class FirebaseAppInitializer {
  const FirebaseAppInitializer();

  Future<void> initialize({AppConfig? appConfig}) async {
    final resolvedAppConfig = appConfig;
    final options = _resolveOptions(resolvedAppConfig);
    debugPrint(
      'FirebaseAppInitializer: a iniciar para ${EnvironmentConfig.flavorName} '
      '(${options.projectId}).',
    );
    try {
      final existingApp = Firebase.app();
      debugPrint(
        'FirebaseAppInitializer: app Firebase existente (${existingApp.name}); a usar.',
      );
      return;
    } on FirebaseException catch (error) {
      if (error.code != 'no-app') {
        debugPrint(
          'FirebaseAppInitializer: falha ao obter app Firebase existente: ${error.code}.',
        );
        rethrow;
      }
    }
    if (Firebase.apps.isNotEmpty) {
      debugPrint(
        'FirebaseAppInitializer: instância Firebase já inicializada; a ignorar.',
      );
      return;
    }
    try {
      await Firebase.initializeApp(
        options: options,
      );
      debugPrint('FirebaseAppInitializer: inicialização concluída.');
    } on FirebaseException catch (error) {
      if (error.code == 'duplicate-app') {
        debugPrint(
          'FirebaseAppInitializer: app Firebase já criada pelo Android; a continuar.',
        );
        return;
      }
      debugPrint(
        'FirebaseAppInitializer: falha ao inicializar Firebase: ${error.code}.',
      );
      rethrow;
    }
  }

  FirebaseOptions _resolveOptions(AppConfig? appConfig) {
    final baseOptions = DefaultFirebaseOptions.currentPlatform;
    final overrideProjectId = appConfig?.firebaseProjectIdOverride?.trim();
    if (overrideProjectId == null ||
        overrideProjectId.isEmpty ||
        overrideProjectId == baseOptions.projectId) {
      return baseOptions;
    }

    final emulatorConfig = appConfig?.firebaseEmulatorConfig;
    return baseOptions.copyWith(
      projectId: overrideProjectId,
      authDomain: '$overrideProjectId.firebaseapp.com',
      databaseURL:
          emulatorConfig?.realtimeDatabaseUrl ?? baseOptions.databaseURL,
      storageBucket: emulatorConfig?.storageBucket ?? baseOptions.storageBucket,
    );
  }
}
