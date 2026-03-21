// ignore_for_file: type=lint

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;

import 'app/config/environment_config.dart';

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return EnvironmentConfig.isDev ? androidDev : androidProd;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for macos.',
        );
      case TargetPlatform.windows:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for windows.',
        );
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBaQWO1uR1-qxCARCLuDxpwQ7H9tVyFjbc',
    appId: '1:451122835320:web:61d324bd4f29e2c22ba28d',
    messagingSenderId: '451122835320',
    projectId: 'local-transport-482015',
    authDomain: 'local-transport-482015.firebaseapp.com',
    databaseURL:
        'https://local-transport-482015-default-rtdb.europe-west1.firebasedatabase.app',
    storageBucket: 'local-transport-482015.firebasestorage.app',
    measurementId: 'G-1W5M9JGBP6',
  );

  static const FirebaseOptions androidDev = FirebaseOptions(
    apiKey: 'AIzaSyAogYxUvVE2X07N44fPXnvVCiN8zLxTpEE',
    appId: '1:451122835320:android:ebbb15573a453adc2ba28d',
    messagingSenderId: '451122835320',
    projectId: 'local-transport-482015',
    databaseURL:
        'https://local-transport-482015-default-rtdb.europe-west1.firebasedatabase.app',
    storageBucket: 'local-transport-482015.firebasestorage.app',
  );

  static const FirebaseOptions androidProd = FirebaseOptions(
    apiKey: 'AIzaSyAzq_mFnubkGlTZ15CRIwaIZ5p0XVbKQ30',
    appId: '1:722072269832:android:fa0ee7d404317feff4cdbd',
    messagingSenderId: '722072269832',
    projectId: 'local-transport-prod',
    databaseURL:
        'https://local-transport-prod-default-rtdb.europe-west1.firebasedatabase.app',
    storageBucket: 'local-transport-prod.firebasestorage.app',
  );

  // iOS remains on the existing dev Firebase app until the Apple app is created.
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyA-LzERNA3XY0wlH8DFtLy4rX68e3aD2Ic',
    appId: '1:451122835320:ios:8c114675f2fc96de2ba28d',
    messagingSenderId: '451122835320',
    projectId: 'local-transport-482015',
    databaseURL:
        'https://local-transport-482015-default-rtdb.europe-west1.firebasedatabase.app',
    storageBucket: 'local-transport-482015.firebasestorage.app',
    iosBundleId: 'com.example.localTransport',
  );
}
