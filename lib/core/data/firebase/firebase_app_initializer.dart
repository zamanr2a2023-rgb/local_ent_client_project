import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../../../app/config/environment_config.dart';
import 'firebase_options_resolver.dart';

class FirebaseAppInitializer {
  const FirebaseAppInitializer({
    FirebaseOptionsResolver optionsResolver = const FirebaseOptionsResolver(),
  }) : _optionsResolver = optionsResolver;

  final FirebaseOptionsResolver _optionsResolver;

  Future<void> initialize() async {
    debugPrint(
      'FirebaseAppInitializer: a iniciar para ${EnvironmentConfig.flavorName}.',
    );
    _logMissingValues();
    final options = _optionsResolver.resolve();
    await Firebase.initializeApp(options: options);
    debugPrint('FirebaseAppInitializer: inicialização concluída.');
  }

  void _logMissingValues() {
    _logIfMissing('apiKey', EnvironmentConfig.firebaseApiKey);
    _logIfMissing('projectId', EnvironmentConfig.firebaseProjectId);
    _logIfMissing(
      'messagingSenderId',
      EnvironmentConfig.firebaseMessagingSenderId,
    );
    _logIfMissing('storageBucket', EnvironmentConfig.firebaseStorageBucket);
    _logIfMissing(
      'androidAppId',
      EnvironmentConfig.firebaseAndroidAppId,
    );
    _logIfMissing('iosAppId', EnvironmentConfig.firebaseIosAppId);
  }

  void _logIfMissing(String label, String value) {
    if (value.isEmpty) {
      debugPrint(
        'FirebaseAppInitializer: valor em falta para $label (${EnvironmentConfig.flavorName}).',
      );
    }
  }
}
