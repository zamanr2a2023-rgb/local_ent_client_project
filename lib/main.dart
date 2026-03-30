import 'package:flutter/foundation.dart';

import 'app/application/bootstrap/local_transport_app_bootstrap.dart';
import 'app/config/app_config.dart';
import 'app/config/environment_config.dart';

void main() async {
  debugPrint('Local Transport app starting');
  debugPrint('Ambiente ativo: ${EnvironmentConfig.flavorName}.');
  if (EnvironmentConfig.googleMapsApiKey.isEmpty) {
    debugPrint(
      'Chave Google Maps não configurada para ${EnvironmentConfig.flavorName}.',
    );
  }
  final bootstrap = const LocalTransportAppBootstrap();
  await bootstrap.run(appConfig: AppConfig.fromEnvironment());
}
