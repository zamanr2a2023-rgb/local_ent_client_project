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
    final shouldRecreateDefaultApp =
        resolvedAppConfig?.useFirebaseEmulators ?? false;
    debugPrint(
      'FirebaseAppInitializer: a iniciar para ${EnvironmentConfig.flavorName} '
      '(${options.projectId}).',
    );
    FirebaseApp? existingApp;
    try {
      existingApp = Firebase.app();
      final existingProjectId = existingApp.options.projectId;
      if (shouldRecreateDefaultApp && existingProjectId != options.projectId) {
        debugPrint(
          'FirebaseAppInitializer: app Firebase existente '
          '($existingProjectId) difere do projeto do emulador '
          '(${options.projectId}); a recriar app por omissão.',
        );
        await existingApp.delete();
        existingApp = null;
      }
    } on FirebaseException catch (error) {
      if (error.code != 'no-app') {
        debugPrint(
          'FirebaseAppInitializer: falha ao obter app Firebase existente: ${error.code}.',
        );
        rethrow;
      }
    }

    if (existingApp != null) {
      debugPrint(
        'FirebaseAppInitializer: app Firebase existente (${existingApp.name}); a usar.',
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
        final duplicateApp = Firebase.app();
        final duplicateProjectId = duplicateApp.options.projectId;
        if (shouldRecreateDefaultApp &&
            duplicateProjectId != options.projectId) {
          debugPrint(
            'FirebaseAppInitializer: app Firebase duplicada '
            '($duplicateProjectId) difere do projeto do emulador '
            '(${options.projectId}); a recriar app por omissão.',
          );
          await duplicateApp.delete();
          await Firebase.initializeApp(options: options);
          debugPrint(
            'FirebaseAppInitializer: app Firebase recriada para '
            '${options.projectId}.',
          );
          return;
        }
        debugPrint(
          'FirebaseAppInitializer: app Firebase já criada '
          '($duplicateProjectId); a continuar.',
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
