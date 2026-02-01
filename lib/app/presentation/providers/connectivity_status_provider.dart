import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/providers/connectivity_service_provider.dart';

final connectivityStatusProvider = StreamProvider<bool>((ref) {
  return ref.watch(connectivityServiceProvider).onConnectivityChanged;
});
