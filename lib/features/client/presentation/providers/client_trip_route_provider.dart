import 'dart:developer' as developer;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../trips/domain/entities/geo_bounds.dart';
import '../../../trips/domain/entities/trip_route_estimate.dart';
import '../../../trips/domain/entities/trip_route_point.dart';
import '../../../trips/application/providers/trips_domain_providers.dart';
import 'client_trip_detail_provider.dart';

class ClientTripRouteSnapshot {
  final TripRouteEstimate route;
  final GeoBounds? routeBounds;

  const ClientTripRouteSnapshot({
    required this.route,
    required this.routeBounds,
  });
}

final clientTripRouteProvider = FutureProvider.autoDispose
    .family<ClientTripRouteSnapshot?, String>((ref, tripId) async {
      developer.log(
        'A carregar rota para a viagem $tripId.',
        name: 'ClientTripRouteProvider',
      );
      final trip = await ref.watch(clientTripDetailProvider(tripId).future);
      if (trip == null) {
        developer.log(
          'Viagem $tripId indisponível para calcular rota.',
          name: 'ClientTripRouteProvider',
        );
        return null;
      }
      final calculateRouteBounds = ref.watch(calculateRouteBoundsProvider);
      final getTripPathRoute = ref.watch(getTripPathRouteProvider);
      final storedRoute = await getTripPathRoute(tripId);
      if (storedRoute != null) {
        return ClientTripRouteSnapshot(
          route: storedRoute,
          routeBounds: storedRoute.polylinePoints.isEmpty
              ? null
              : calculateRouteBounds(storedRoute),
        );
      }
      final lifecycle = WidgetsBinding.instance.lifecycleState;
      final isForeground =
          lifecycle == null || lifecycle == AppLifecycleState.resumed;
      if (!isForeground) {
        developer.log(
          'App em background. A ignorar Directions API para $tripId.',
          name: 'ClientTripRouteProvider',
        );
        return null;
      }
      final getTripRoute = ref.watch(getTripRouteProvider);
      final route = await getTripRoute(
        origin: TripRoutePoint(
          latitude: trip.pickup.latitude,
          longitude: trip.pickup.longitude,
        ),
        destination: TripRoutePoint(
          latitude: trip.destination.latitude,
          longitude: trip.destination.longitude,
        ),
      );
      return ClientTripRouteSnapshot(
        route: route,
        routeBounds: route.polylinePoints.isEmpty
            ? null
            : calculateRouteBounds(route),
      );
    });
