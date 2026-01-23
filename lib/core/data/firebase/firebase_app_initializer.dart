import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../../../app/config/environment_config.dart';

class FirebaseAppInitializer {
  const FirebaseAppInitializer();

  Future<void> initialize() async {
    debugPrint(
      'FirebaseAppInitializer: a iniciar para ${EnvironmentConfig.flavorName}.',
    );
    await Firebase.initializeApp();
    debugPrint('FirebaseAppInitializer: inicialização concluída.');
  }
}
