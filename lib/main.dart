import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'app/config/environment_config.dart';
import 'app/di/provider_overrides.dart';
import 'core/data/firebase/firebase_app_initializer.dart';
import 'core/data/firebase/firebase_messaging_background_handler.dart';
import 'core/data/firebase/providers/firebase_messaging_initializer_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations(<DeviceOrientation>[
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  debugPrint('Local Transport app starting');
  debugPrint('Ambiente ativo: ${EnvironmentConfig.flavorName}.');
  if (EnvironmentConfig.googleMapsApiKey.isEmpty) {
    debugPrint(
      'Chave Google Maps não configurada para ${EnvironmentConfig.flavorName}.',
    );
  }
  await const FirebaseAppInitializer().initialize();
  registerFirebaseMessagingBackgroundHandler();
  final container = ProviderContainer(
    overrides: buildProviderOverrides(),
  );
  await container.read(firebaseMessagingInitializerProvider).initialize();
  debugPrint('A configurar dependências com Riverpod.');
  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const LocalTransportApp(),
    ),
  );
}
