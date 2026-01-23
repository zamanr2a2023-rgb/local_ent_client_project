import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'app/di/provider_overrides.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  debugPrint('Local Transport app starting');
  debugPrint('A configurar dependências com Riverpod.');
  await SystemChrome.setPreferredOrientations(<DeviceOrientation>[
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  runApp(
    ProviderScope(
      overrides: buildProviderOverrides(),
      child: const LocalTransportApp(),
    ),
  );
}
