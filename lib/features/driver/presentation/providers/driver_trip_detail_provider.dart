import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../trips/domain/entities/trip.dart';
import '../../../trips/domain/entities/trip_receipt.dart';
import '../../../trips/domain/entities/trip_timeline_entry.dart';
import '../../../trips/domain/providers/trips_domain_providers.dart';

class DriverTripDetailData {
  const DriverTripDetailData({
    required this.trip,
    required this.timeline,
    required this.receipt,
  });

  final Trip trip;
  final List<TripTimelineEntry> timeline;
  final TripReceipt receipt;
}

final driverTripDetailProvider =
    FutureProvider.autoDispose.family<DriverTripDetailData?, String>(
  (ref, tripId) async {
    developer.log(
      'A obter detalhe da viagem do motorista $tripId.',
      name: 'DriverTripDetailProvider',
    );
    final getTripById = ref.watch(getTripByIdProvider);
    final getTripEvents = ref.watch(getTripEventsProvider);
    final buildTimeline = ref.watch(buildTripTimelineProvider);
    final buildReceipt = ref.watch(buildTripReceiptProvider);

    final trip = await getTripById(tripId);
    if (trip == null) {
      return null;
    }
    final events = await getTripEvents(tripId: trip.id);
    final timeline = buildTimeline(trip: trip, events: events);
    final receipt = buildReceipt(trip);
    return DriverTripDetailData(
      trip: trip,
      timeline: timeline,
      receipt: receipt,
    );
  },
);
