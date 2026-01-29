import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/config/environment_config.dart';
import '../../../../core/data/network/providers/http_client_provider.dart';
import '../services/google_directions_route_data_source.dart';

final tripRouteDataSourceProvider = Provider<GoogleDirectionsRouteDataSource>(
  (ref) {
    return GoogleDirectionsRouteDataSource(
      client: ref.watch(httpClientProvider),
      apiKey: EnvironmentConfig.googleDirectionsApiKey,
    );
  },
);
