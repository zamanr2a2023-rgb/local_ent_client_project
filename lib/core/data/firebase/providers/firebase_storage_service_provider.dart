import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/config/app_config_provider.dart';
import '../firebase_storage_service.dart';

final firebaseStorageServiceProvider = Provider<FirebaseStorageService>((ref) {
  final appConfig = ref.watch(appConfigProvider);
  final emulatorConfig = appConfig.firebaseEmulatorConfig;
  final storage = appConfig.useFirebaseEmulators && emulatorConfig != null
      ? FirebaseStorage.instanceFor(
          app: Firebase.app(),
          bucket: emulatorConfig.storageBucket,
        )
      : FirebaseStorage.instanceFor(app: Firebase.app());
  return FirebaseStorageService(storage);
});
