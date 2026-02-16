import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../driver/domain/entities/driver_location.dart';
import '../../../driver/application/providers/driver_domain_providers.dart';
import '../../../trips/presentation/providers/current_trip_provider.dart';

final currentTripDriverLocationProvider =
    StreamProvider.autoDispose<DriverLocation?>((ref) {
      final trip = ref.watch(currentTripProvider);
      final driverId = trip?.participants.driverId;
      if (driverId == null || driverId.isEmpty) {
        developer.log(
          'Sem driverId para acompanhar localização.',
          name: 'CurrentTripDriverLocationProvider',
        );
        return Stream<DriverLocation?>.value(null);
      }
      final watchDriverLocation = ref.watch(watchDriverLocationProvider);
      return watchDriverLocation(driverId);
    });
