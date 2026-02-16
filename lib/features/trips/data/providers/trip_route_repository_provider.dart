import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/repositories/trip_route_repository.dart';
import '../repositories/trip_route_repository_impl.dart';
import 'trip_route_data_source_provider.dart';

final tripRouteRepositoryImplementationProvider = Provider<TripRouteRepository>(
  (ref) {
    return TripRouteRepositoryImpl(
      ref.watch(tripRouteDataSourceProvider),
    );
  },
);
