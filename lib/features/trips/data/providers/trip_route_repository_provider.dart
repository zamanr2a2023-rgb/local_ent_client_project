import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/repositories/trip_route_repository.dart';
import '../repositories/trip_route_repository_impl.dart';

final tripRouteRepositoryImplementationProvider =
    Provider<TripRouteRepository>((ref) {
  return TripRouteRepositoryImpl();
});
