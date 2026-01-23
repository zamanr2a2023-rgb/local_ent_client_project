import 'dart:developer' as developer;

import '../entities/trip.dart';
import '../entities/trip_event.dart';
import '../entities/trip_extension_request.dart';
import '../entities/trip_extension_status.dart';
import '../entities/trip_metering_snapshot.dart';
import '../entities/trip_participants.dart';
import '../entities/trip_request.dart';
import '../entities/trip_state.dart';
import '../entities/trip_timestamps.dart';
import '../repositories/trip_event_repository.dart';
import '../repositories/trip_repository.dart';
import '../services/trip_id_generator.dart';

class RequestTrip {
  RequestTrip(
    this._tripRepository,
    this._tripEventRepository,
    this._tripIdGenerator,
  );

  final TripRepository _tripRepository;
  final TripEventRepository _tripEventRepository;
  final TripIdGenerator _tripIdGenerator;

  Future<Trip> call(TripRequest request) async {
    final tripId = _tripIdGenerator.generateTripId();
    final trip = Trip(
      id: tripId,
      state: TripState.requested,
      participants: TripParticipants(clientId: request.clientId),
      pickup: request.pickup,
      destination: request.destination,
      transportType: request.transportType,
      pricingSnapshot: request.pricingSnapshot,
      meteringSnapshot: const TripMeteringSnapshot(
        totalMinutes: 0,
        totalWaitMinutes: 0,
        totalDistanceKm: 0,
        estimatedCostCents: 0,
      ),
      timestamps: const TripTimestamps(),
      extensionRequest: const TripExtensionRequest(
        status: TripExtensionStatus.none,
      ),
    );
    developer.log(
      'A criar pedido de viagem para ${request.clientId}.',
      name: 'RequestTrip',
    );
    await _tripRepository.createTrip(trip);
    final event = TripEvent(
      id: _tripIdGenerator.generateTripEventId(tripId),
      tripId: tripId,
      fromState: TripState.requested,
      toState: TripState.requested,
      actorId: request.clientId,
    );
    await _tripEventRepository.recordEvent(event);
    developer.log(
      'Pedido de viagem $tripId criado com evento registado.',
      name: 'RequestTrip',
    );
    return trip;
  }
}
