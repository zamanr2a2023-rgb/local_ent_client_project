import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/config/app_config_provider.dart';
import '../../../../app/config/environment_config.dart';
import 'auth_service_provider.dart';
import '../realtime_db_service.dart';

final realtimeDbServiceProvider = Provider<RealtimeDbService>((ref) {
  final appConfig = ref.watch(appConfigProvider);
  final authService = ref.watch(authServiceProvider);
  final emulatorConfig = appConfig.firebaseEmulatorConfig;
  final databaseUrl = EnvironmentConfig.realtimeDatabaseUrl;
  final app = Firebase.app();
  Future<bool> recoverAuthentication() async {
    final user = authService.currentUser();
    if (user == null) {
      debugPrint(
        'RealtimeDbServiceProvider: sem utilizador autenticado para RTDB. '
        'A terminar sessão local.',
      );
      await authService.signOut();
      return false;
    }
    try {
      final token = await authService.getIdToken(user, forceRefresh: true);
      final hasToken = token?.trim().isNotEmpty ?? false;
      if (hasToken) {
        debugPrint(
          'RealtimeDbServiceProvider: token RTDB refrescado com sucesso.',
        );
        return true;
      }
    } catch (error, stackTrace) {
      debugPrint(
        'RealtimeDbServiceProvider: falha ao refrescar token RTDB: $error',
      );
      debugPrintStack(stackTrace: stackTrace);
    }
    await authService.signOut();
    return false;
  }

  Future<void> terminateSessionAfterPersistentPermissionDenied() async {
    debugPrint(
      'RealtimeDbServiceProvider: permission-denied persistente após refresh. '
      'A terminar sessão local.',
    );
    await authService.signOut();
  }

  if (appConfig.useFirebaseEmulators && emulatorConfig != null) {
    debugPrint(
      'RealtimeDbServiceProvider: a usar emulador em ${emulatorConfig.realtimeDatabaseUrl}.',
    );
    return RealtimeDbService(
      FirebaseDatabase.instanceFor(
        app: app,
        databaseURL: emulatorConfig.realtimeDatabaseUrl,
      ),
      authRecoveryHandler: recoverAuthentication,
      currentUserIdReader: () => authService.currentUser()?.uid,
      persistentPermissionDeniedHandler:
          terminateSessionAfterPersistentPermissionDenied,
    );
  }
  if (databaseUrl.isEmpty) {
    debugPrint(
      'RealtimeDbServiceProvider: sem URL explícita; a usar instância padrão.',
    );
    return RealtimeDbService(
      FirebaseDatabase.instance,
      authRecoveryHandler: recoverAuthentication,
      currentUserIdReader: () => authService.currentUser()?.uid,
      persistentPermissionDeniedHandler:
          terminateSessionAfterPersistentPermissionDenied,
    );
  }
  debugPrint(
    'RealtimeDbServiceProvider: a usar URL $databaseUrl.',
  );
  return RealtimeDbService(
    FirebaseDatabase.instanceFor(
      app: app,
      databaseURL: databaseUrl,
    ),
    authRecoveryHandler: recoverAuthentication,
    currentUserIdReader: () => authService.currentUser()?.uid,
    persistentPermissionDeniedHandler:
        terminateSessionAfterPersistentPermissionDenied,
  );
});
