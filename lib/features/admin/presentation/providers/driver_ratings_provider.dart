import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../trips/domain/entities/driver_ratings_summary.dart';
import '../../../trips/application/providers/trips_domain_providers.dart';

final driverRatingsProvider = FutureProvider.autoDispose
    .family<DriverRatingsSummary, String>((ref, driverId) async {
      developer.log(
        'A carregar avaliações do motorista $driverId.',
        name: 'DriverRatingsProvider',
      );
      final getDriverTrips = ref.watch(getDriverTripsProvider);
      final buildSummary = ref.watch(buildDriverRatingsSummaryProvider);
      final trips = await getDriverTrips(driverId: driverId);
      return buildSummary(trips);
    });
