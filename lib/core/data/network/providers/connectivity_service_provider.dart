import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../services/connectivity_service.dart';
import '../connectivity_plus_service.dart';

final connectivityServiceImplementationProvider = Provider<ConnectivityService>(
  (ref) {
    final service = ConnectivityPlusService(Connectivity());
    ref.onDispose(service.dispose);
    return service;
  },
);
