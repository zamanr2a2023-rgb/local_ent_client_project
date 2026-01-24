import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../connectivity_service.dart';

final connectivityServiceProvider = Provider<ConnectivityService>((ref) {
  throw UnimplementedError('ConnectivityService deve ser fornecido.');
});
