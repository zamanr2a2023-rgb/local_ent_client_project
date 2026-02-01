import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/config/environment_config.dart';
import '../realtime_db_service.dart';

final realtimeDbServiceProvider = Provider<RealtimeDbService>((ref) {
  final databaseUrl = EnvironmentConfig.realtimeDatabaseUrl;
  final app = Firebase.app();
  if (databaseUrl.isEmpty) {
    debugPrint(
      'RealtimeDbServiceProvider: sem URL explícita; a usar instância padrão.',
    );
    return RealtimeDbService(FirebaseDatabase.instance);
  }
  debugPrint(
    'RealtimeDbServiceProvider: a usar URL $databaseUrl.',
  );
  return RealtimeDbService(
    FirebaseDatabase.instanceFor(
      app: app,
      databaseURL: databaseUrl,
    ),
  );
});
