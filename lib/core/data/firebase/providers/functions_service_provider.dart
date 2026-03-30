import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/config/app_config_provider.dart';
import '../functions_service.dart';

final functionsServiceProvider = Provider<FunctionsService>((ref) {
  return FunctionsService(
    FirebaseFunctions.instanceFor(app: Firebase.app()),
    appConfig: ref.watch(appConfigProvider),
  );
});
