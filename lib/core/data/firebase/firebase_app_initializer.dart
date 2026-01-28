import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../../../app/config/environment_config.dart';
import '../../../firebase_options.dart';

class FirebaseAppInitializer {
  const FirebaseAppInitializer();

  Future<void> initialize() async {
    debugPrint(
      'FirebaseAppInitializer: a iniciar para ${EnvironmentConfig.flavorName}.',
    );
    if (Firebase.apps.isNotEmpty) {
      debugPrint(
        'FirebaseAppInitializer: instância Firebase já inicializada; a ignorar.',
      );
      return;
    }
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    debugPrint('FirebaseAppInitializer: inicialização concluída.');
  }
}
