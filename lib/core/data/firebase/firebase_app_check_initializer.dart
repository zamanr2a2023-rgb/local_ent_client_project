import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:flutter/foundation.dart';

class FirebaseAppCheckInitializer {
  const FirebaseAppCheckInitializer();

  Future<void> initialize() async {
    if (kIsWeb) {
      debugPrint(
        'FirebaseAppCheckInitializer: Web fora de escopo nesta entrega; inicialização ignorada.',
      );
      return;
    }
    try {
      await FirebaseAppCheck.instance.activate(
        androidProvider: kDebugMode
            ? AndroidProvider.debug
            : AndroidProvider.playIntegrity,
        appleProvider: kDebugMode
            ? AppleProvider.debug
            : AppleProvider.appAttestWithDeviceCheckFallback,
      );
      debugPrint('FirebaseAppCheckInitializer: App Check ativado.');
    } catch (error, stackTrace) {
      debugPrint('CRITICAL: falha ao ativar App Check: $error');
      debugPrintStack(stackTrace: stackTrace);
      rethrow;
    }
  }
}
