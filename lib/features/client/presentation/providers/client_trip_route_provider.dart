import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../trips/domain/entities/trip_route_estimate.dart';
import '../../../trips/domain/entities/trip_route_point.dart';
import '../../../trips/domain/providers/trips_domain_providers.dart';
import 'client_trip_detail_provider.dart';

final clientTripRouteProvider = FutureProvider.autoDispose
    .family<TripRouteEstimate?, String>((ref, tripId) async {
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
      final getTripPathRoute = ref.watch(getTripPathRouteProvider);
      final storedRoute = await getTripPathRoute(tripId);
      if (storedRoute != null) {
        return storedRoute;
      }
      final getTripRoute = ref.watch(getTripRouteProvider);
      return getTripRoute(
        origin: TripRoutePoint(
          latitude: trip.pickup.latitude,
          longitude: trip.pickup.longitude,
        ),
        destination: TripRoutePoint(
          latitude: trip.destination.latitude,
          longitude: trip.destination.longitude,
        ),
      );
    });
