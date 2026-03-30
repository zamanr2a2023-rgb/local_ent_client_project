import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';

import '../../../app/config/app_config.dart';

class FirebaseRuntimeConfigurator {
  const FirebaseRuntimeConfigurator();

  static const List<String> _functionsRegions = <String>[
    'europe-southwest1',
    'europe-west1',
  ];

  Future<void> configure({required AppConfig appConfig}) async {
    if (!appConfig.useFirebaseEmulators) {
      return;
    }

    final emulatorConfig = appConfig.firebaseEmulatorConfig!;
    final app = Firebase.app();
    debugPrint(
      'FirebaseRuntimeConfigurator: a ligar SDKs aos emuladores '
      '(projectId=${emulatorConfig.projectId}, host=${emulatorConfig.host}).',
    );

    await FirebaseAuth.instanceFor(
      app: app,
    ).useAuthEmulator(emulatorConfig.host, emulatorConfig.authPort);

    final firestore = FirebaseFirestore.instanceFor(app: app);
    firestore.useFirestoreEmulator(
      emulatorConfig.host,
      emulatorConfig.firestorePort,
    );
    firestore.settings = Settings(
      persistenceEnabled: !appConfig.disableFirestorePersistence,
      sslEnabled: false,
    );

    FirebaseDatabase.instanceFor(
      app: app,
      databaseURL: emulatorConfig.realtimeDatabaseUrl,
    ).useDatabaseEmulator(
      emulatorConfig.host,
      emulatorConfig.realtimeDatabasePort,
    );

    await FirebaseStorage.instanceFor(
      app: app,
      bucket: emulatorConfig.storageBucket,
    ).useStorageEmulator(
      emulatorConfig.host,
      emulatorConfig.storagePort,
    );

    for (final region in _functionsRegions) {
      final functions = FirebaseFunctions.instanceFor(app: app, region: region);
      functions.useFunctionsEmulator(
        emulatorConfig.host,
        emulatorConfig.functionsPort,
      );
    }
  }
}
