import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../../../app/config/environment_config.dart';

class FirebaseOptionsResolver {
  const FirebaseOptionsResolver();

  FirebaseOptions resolve() {
    if (kIsWeb) {
      throw UnsupportedError('FirebaseOptionsResolver: web não suportado.');
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return FirebaseOptions(
          apiKey: EnvironmentConfig.firebaseApiKey,
          appId: EnvironmentConfig.firebaseAndroidAppId,
          messagingSenderId: EnvironmentConfig.firebaseMessagingSenderId,
          projectId: EnvironmentConfig.firebaseProjectId,
          storageBucket: EnvironmentConfig.firebaseStorageBucket,
        );
      case TargetPlatform.iOS:
        return FirebaseOptions(
          apiKey: EnvironmentConfig.firebaseApiKey,
          appId: EnvironmentConfig.firebaseIosAppId,
          messagingSenderId: EnvironmentConfig.firebaseMessagingSenderId,
          projectId: EnvironmentConfig.firebaseProjectId,
          storageBucket: EnvironmentConfig.firebaseStorageBucket,
        );
      default:
        throw UnsupportedError(
          'FirebaseOptionsResolver: plataforma não suportada.',
        );
    }
  }
}
