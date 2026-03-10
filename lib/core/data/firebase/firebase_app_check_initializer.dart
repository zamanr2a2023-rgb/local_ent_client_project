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
      if (kDebugMode) {
        debugPrint(
          'FirebaseAppCheckInitializer: Debug provider ativo. '
          'Regista o token emitido na consola em Firebase Console > App Check > Manage debug tokens '
          'antes de testar forgot password ou outros callables protegidos.',
        );
      }
      await FirebaseAppCheck.instance.activate(
        androidProvider: kDebugMode
            ? AndroidProvider.debug
            : AndroidProvider.playIntegrity,
        appleProvider: kDebugMode
            ? AppleProvider.debug
            : AppleProvider.appAttestWithDeviceCheckFallback,
      );
      debugPrint(
        kDebugMode
            ? 'FirebaseAppCheckInitializer: App Check debug provider ativado.'
            : 'FirebaseAppCheckInitializer: App Check ativado.',
      );
    } catch (error, stackTrace) {
      debugPrint('CRITICAL: falha ao ativar App Check: $error');
      debugPrintStack(stackTrace: stackTrace);
      rethrow;
    }
  }
}
