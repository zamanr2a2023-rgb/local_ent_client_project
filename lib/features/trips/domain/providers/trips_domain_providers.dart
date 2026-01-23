import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../repositories/trip_route_repository.dart';
import '../repositories/trips_repository.dart';
import '../usecases/get_trip_route.dart';
import '../usecases/get_trips_status.dart';

final tripsRepositoryProvider = Provider<TripsRepository>((ref) {
  throw UnimplementedError('TripsRepository deve ser fornecido.');
});

final tripRouteRepositoryProvider = Provider<TripRouteRepository>((ref) {
  throw UnimplementedError('TripRouteRepository deve ser fornecido.');
});

final getTripsStatusProvider = Provider<GetTripsStatus>((ref) {
  return GetTripsStatus(ref.watch(tripsRepositoryProvider));
});

final getTripRouteProvider = Provider<GetTripRoute>((ref) {
  return GetTripRoute(ref.watch(tripRouteRepositoryProvider));
});
