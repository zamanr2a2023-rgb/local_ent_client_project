import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../functions_service.dart';

final functionsServiceProvider = Provider<FunctionsService>((ref) {
  return FunctionsService(FirebaseFunctions.instance);
});
