import 'package:flutter_test/flutter_test.dart';
import 'package:local_transport/features/trips/domain/entities/geo_point.dart';
import 'package:local_transport/features/trips/domain/entities/trip.dart';
import 'package:local_transport/features/trips/domain/entities/trip_status.dart';
import 'package:local_transport/features/trips/domain/rules/trip_state_machine.dart';

void main() {
  group('TripStateMachine', () {
    test('allows the happy path workflow', () {
      final machine = TripStateMachine();
      final trip = Trip(
        id: 'trip-1',
        riderId: 'rider-1',
        status: TripStatus.requested,
        requestedAt: DateTime.utc(2024, 1, 1),
        updatedAt: DateTime.utc(2024, 1, 1),
        pickup: const GeoPoint(latitude: 38.7223, longitude: -9.1393),
        dropoff: const GeoPoint(latitude: 38.7369, longitude: -9.1427),
      );

      final assigned = machine.transition(
        trip: trip,
        nextStatus: TripStatus.assigned,
        timestamp: DateTime.utc(2024, 1, 1, 0, 1),
      );
      final accepted = machine.transition(
        trip: assigned,
        nextStatus: TripStatus.accepted,
        timestamp: DateTime.utc(2024, 1, 1, 0, 2),
      );
      final enRoute = machine.transition(
        trip: accepted,
        nextStatus: TripStatus.enRoute,
        timestamp: DateTime.utc(2024, 1, 1, 0, 3),
      );
      final arrived = machine.transition(
        trip: enRoute,
        nextStatus: TripStatus.arrived,
        timestamp: DateTime.utc(2024, 1, 1, 0, 4),
      );
      final inTrip = machine.transition(
        trip: arrived,
        nextStatus: TripStatus.inTrip,
        timestamp: DateTime.utc(2024, 1, 1, 0, 5),
      );
      final atDestination = machine.transition(
        trip: inTrip,
        nextStatus: TripStatus.atDestination,
        timestamp: DateTime.utc(2024, 1, 1, 0, 6),
      );
      final extensionWindow = machine.transition(
        trip: atDestination,
        nextStatus: TripStatus.extensionWindow,
        timestamp: DateTime.utc(2024, 1, 1, 0, 7),
      );
      final finalized = machine.transition(
        trip: extensionWindow,
        nextStatus: TripStatus.finalized,
        timestamp: DateTime.utc(2024, 1, 1, 0, 8, 1),
      );

      expect(finalized.status, TripStatus.finalized);
      expect(finalized.updatedAt, DateTime.utc(2024, 1, 1, 0, 8, 1));
    });

    test('rejects invalid transitions', () {
      final machine = TripStateMachine();
      final trip = Trip(
        id: 'trip-2',
        riderId: 'rider-2',
        status: TripStatus.requested,
        requestedAt: DateTime.utc(2024, 2, 1),
        updatedAt: DateTime.utc(2024, 2, 1),
        pickup: const GeoPoint(latitude: 38.7223, longitude: -9.1393),
        dropoff: const GeoPoint(latitude: 38.7369, longitude: -9.1427),
      );

      expect(
        () => machine.transition(
          trip: trip,
          nextStatus: TripStatus.accepted,
          timestamp: DateTime.utc(2024, 2, 1, 0, 1),
        ),
        throwsA(isA<StateError>()),
      );
    });

    test('prevents changes after finalization', () {
      final machine = TripStateMachine();
      final trip = Trip(
        id: 'trip-3',
        riderId: 'rider-3',
        status: TripStatus.finalized,
        requestedAt: DateTime.utc(2024, 3, 1),
        updatedAt: DateTime.utc(2024, 3, 1),
        pickup: const GeoPoint(latitude: 38.7223, longitude: -9.1393),
        dropoff: const GeoPoint(latitude: 38.7369, longitude: -9.1427),
      );

      expect(
        machine.canTransition(trip.status, TripStatus.finalized),
        isFalse,
      );
      expect(
        () => machine.transition(
          trip: trip,
          nextStatus: TripStatus.charged,
          timestamp: DateTime.utc(2024, 3, 1, 0, 1),
        ),
        throwsA(isA<StateError>()),
      );
    });

    test('blocks finalization before extension window elapses', () {
      final machine = TripStateMachine();
      final trip = Trip(
        id: 'trip-4',
        riderId: 'rider-4',
        status: TripStatus.extensionWindow,
        requestedAt: DateTime.utc(2024, 4, 1),
        updatedAt: DateTime.utc(2024, 4, 1, 0, 0),
        pickup: const GeoPoint(latitude: 38.7223, longitude: -9.1393),
        dropoff: const GeoPoint(latitude: 38.7369, longitude: -9.1427),
      );

      expect(
        () => machine.transition(
          trip: trip,
          nextStatus: TripStatus.finalized,
          timestamp: DateTime.utc(2024, 4, 1, 0, 0, 30),
        ),
        throwsA(isA<StateError>()),
      );
    });
  });
}
