import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../trips/domain/entities/trip.dart';
import '../../../trips/domain/entities/trip_receipt.dart';
import '../../../trips/domain/entities/trip_timeline_entry.dart';
import '../../../trips/application/providers/trips_domain_providers.dart';

class DriverTripDetailData {
  const DriverTripDetailData({
    required this.trip,
    required this.timeline,
    required this.receipt,
    required this.totalMinutes,
    required this.totalWaitMinutes,
    required this.totalDistanceKm,
  });

  final Trip trip;
  final List<TripTimelineEntry> timeline;
  final TripReceipt receipt;
  final int totalMinutes;
  final int totalWaitMinutes;
  final double totalDistanceKm;
}

final driverTripDetailProvider = FutureProvider.autoDispose
    .family<DriverTripDetailData?, String>(
      (ref, tripId) async {
        developer.log(
          'A obter detalhe da viagem do motorista $tripId.',
          name: 'DriverTripDetailProvider',
        );
        final getTripById = ref.watch(getTripByIdProvider);
        final getTripEvents = ref.watch(getTripEventsProvider);
        final buildTimeline = ref.watch(buildTripTimelineProvider);
        final buildReceipt = ref.watch(buildTripReceiptProvider);
        final getTripPathRoute = ref.watch(getTripPathRouteProvider);

        final trip = await getTripById(tripId);
        if (trip == null) {
          return null;
        }
        final events = await getTripEvents(tripId: trip.id);
        final timeline = buildTimeline(trip: trip, events: events);
        final receipt = buildReceipt(trip);
        final pathRoute = await getTripPathRoute(trip.id);
        final distanceFromPath = pathRoute?.distanceKm ?? 0;
        final durationFromPath = pathRoute?.durationMinutes ?? 0;
        final totalDistanceKm = receipt.totalDistanceKm > 0
            ? receipt.totalDistanceKm
            : distanceFromPath;
        final totalMinutes = receipt.totalMinutes > 0
            ? receipt.totalMinutes
            : durationFromPath;
        final totalWaitMinutes = receipt.totalWaitMinutes;
        return DriverTripDetailData(
          trip: trip,
          timeline: timeline,
          receipt: receipt,
          totalMinutes: totalMinutes,
          totalWaitMinutes: totalWaitMinutes,
          totalDistanceKm: totalDistanceKm,
        );
      },
    );
