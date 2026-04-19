import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/config/app_config_provider.dart';
import '../../../../app/config/environment_config.dart';
import '../realtime_db_auth_session_synchronizer.dart';
import 'auth_service_provider.dart';

final realtimeDbAuthSessionSynchronizerProvider =
    Provider<RealtimeDbAuthSessionSynchronizer>((ref) {
      final appConfig = ref.watch(appConfigProvider);
      final emulatorConfig = appConfig.firebaseEmulatorConfig;
      final databaseUrl = EnvironmentConfig.realtimeDatabaseUrl;
      final app = Firebase.app();
      final database = appConfig.useFirebaseEmulators && emulatorConfig != null
          ? FirebaseDatabase.instanceFor(
              app: app,
              databaseURL: emulatorConfig.realtimeDatabaseUrl,
            )
          : databaseUrl.isEmpty
          ? FirebaseDatabase.instanceFor(app: app)
          : FirebaseDatabase.instanceFor(app: app, databaseURL: databaseUrl);
      return RealtimeDbAuthSessionSynchronizer(
        ref.watch(authServiceProvider),
        database,
      );
    });
