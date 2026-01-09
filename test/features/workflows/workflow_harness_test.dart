import 'package:flutter_test/flutter_test.dart';

import 'package:local_transport/features/trips/domain/entities/driver_response.dart';
import 'package:local_transport/features/trips/domain/entities/geo_point.dart';
import 'package:local_transport/features/trips/domain/entities/trip_status.dart';
import 'package:local_transport/features/trips/domain/use_cases/create_immediate_trip_request.dart';
import 'package:local_transport/features/trips/domain/use_cases/driver_respond_to_trip.dart';
import 'package:local_transport/features/trips/domain/use_cases/mark_trip_no_show.dart';
import 'package:local_transport/features/trips/domain/use_cases/update_trip_status.dart';
import 'package:local_transport/features/reservations/domain/use_cases/create_reservation.dart';
import 'package:local_transport/features/reservations/domain/entities/reservation.dart';
import 'package:local_transport/features/admin/domain/use_cases/update_client_balance.dart';

import '../../support/workflow_test_harness.dart';

void main() {
  group('WorkflowTestHarness', () {
    test('completes a trip workflow and applies a charge', () async {
      final harness = WorkflowTestHarness(
        seedNow: DateTime(2024, 6, 1, 8),
      );
      final profile = harness.store.fetchUserProfile('client-1');
      final initialBalance = profile.balanceCents;

      final trip = await harness.createTripRequestUseCase.execute(
        CreateImmediateTripRequest(
          clientId: 'client-1',
          pickup: const GeoPoint(latitude: 38.72, longitude: -9.13),
          destination: const GeoPoint(latitude: 38.73, longitude: -9.14),
        ),
      );

      final assigned = await harness.assignDriverUseCase.execute(trip.id);
      await harness.driverRespondUseCase.execute(
        DriverRespondToTripRequest(
          tripId: assigned.id,
          response: DriverResponse.accept,
        ),
      );

      await harness.updateTripStatusUseCase.execute(
        UpdateTripStatusRequest(
          tripId: assigned.id,
          nextStatus: TripStatus.enRoute,
        ),
      );
      await harness.updateTripStatusUseCase.execute(
        UpdateTripStatusRequest(
          tripId: assigned.id,
          nextStatus: TripStatus.arrived,
        ),
      );
      await harness.updateTripStatusUseCase.execute(
        UpdateTripStatusRequest(
          tripId: assigned.id,
          nextStatus: TripStatus.inTrip,
        ),
      );
      await harness.updateTripStatusUseCase.execute(
        UpdateTripStatusRequest(
          tripId: assigned.id,
          nextStatus: TripStatus.atDestination,
        ),
      );
      await harness.updateTripStatusUseCase.execute(
        UpdateTripStatusRequest(
          tripId: assigned.id,
          nextStatus: TripStatus.extensionWindow,
        ),
      );
      harness.clock.add(const Duration(minutes: 2));
      final charged = await harness.updateTripStatusUseCase.execute(
        UpdateTripStatusRequest(
          tripId: assigned.id,
          nextStatus: TripStatus.finalized,
        ),
      );

      final updatedProfile = harness.store.fetchUserProfile('client-1');
      expect(charged.status, TripStatus.charged);
      expect(charged.actualFareCents, isNotNull);
      expect(updatedProfile.balanceCents, lessThan(initialBalance));
    });

    test('dispatches reservations only after 05:00', () async {
      final harness = WorkflowTestHarness(
        seedNow: DateTime(2024, 6, 1, 4),
      );
      final reservation = await harness.createReservationUseCase.execute(
        CreateReservationRequest(
          clientId: 'client-1',
          scheduledAt: DateTime(2024, 6, 1, 5),
          pickup: const GeoPoint(latitude: 38.72, longitude: -9.13),
          destination: const GeoPoint(latitude: 38.73, longitude: -9.14),
        ),
      );

      harness.clock.setNow(DateTime(2024, 6, 1, 4, 59));
      final beforeDispatch = await harness.runReservationDispatcherUseCase.execute();
      expect(beforeDispatch, isEmpty);

      harness.clock.setNow(DateTime(2024, 6, 1, 5, 10));
      final dispatched = await harness.runReservationDispatcherUseCase.execute();
      expect(dispatched, isNotEmpty);

      final reservations = await harness.reservationsRepository.fetchReservations(
        clientId: reservation.riderId,
      );
      final updated = reservations.firstWhere((item) => item.id == reservation.id);
      expect(updated.status, ReservationStatus.dispatched);
    });

    test('applies cancellation and no-show fees', () async {
      final harness = WorkflowTestHarness(
        seedNow: DateTime(2024, 6, 1, 8),
      );
      final profile = harness.store.fetchUserProfile('client-1');
      final initialBalance = profile.balanceCents;

      final trip = await harness.createTripRequestUseCase.execute(
        CreateImmediateTripRequest(
          clientId: 'client-1',
          pickup: const GeoPoint(latitude: 38.72, longitude: -9.13),
          destination: const GeoPoint(latitude: 38.73, longitude: -9.14),
        ),
      );
      final assigned = await harness.assignDriverUseCase.execute(trip.id);
      await harness.driverRespondUseCase.execute(
        DriverRespondToTripRequest(
          tripId: assigned.id,
          response: DriverResponse.accept,
        ),
      );
      await harness.updateTripStatusUseCase.execute(
        UpdateTripStatusRequest(
          tripId: assigned.id,
          nextStatus: TripStatus.enRoute,
        ),
      );
      await harness.updateTripStatusUseCase.execute(
        UpdateTripStatusRequest(
          tripId: assigned.id,
          nextStatus: TripStatus.arrived,
        ),
      );

      await harness.cancelTripByClientUseCase.execute(assigned.id);
      final postCancel = harness.store.fetchUserProfile('client-1');
      expect(postCancel.balanceCents, lessThan(initialBalance));

      final noShowTrip = await harness.createTripRequestUseCase.execute(
        CreateImmediateTripRequest(
          clientId: 'client-1',
          pickup: const GeoPoint(latitude: 38.72, longitude: -9.13),
          destination: const GeoPoint(latitude: 38.73, longitude: -9.14),
        ),
      );
      final noShowAssigned = await harness.assignDriverUseCase.execute(noShowTrip.id);
      await harness.driverRespondUseCase.execute(
        DriverRespondToTripRequest(
          tripId: noShowAssigned.id,
          response: DriverResponse.accept,
        ),
      );
      await harness.updateTripStatusUseCase.execute(
        UpdateTripStatusRequest(
          tripId: noShowAssigned.id,
          nextStatus: TripStatus.enRoute,
        ),
      );
      await harness.updateTripStatusUseCase.execute(
        UpdateTripStatusRequest(
          tripId: noShowAssigned.id,
          nextStatus: TripStatus.arrived,
        ),
      );
      harness.clock.add(const Duration(minutes: 6));

      await harness.markTripNoShowUseCase.execute(
        MarkTripNoShowRequest(
          tripId: noShowAssigned.id,
          driverId: noShowAssigned.driverId ?? 'driver-1',
        ),
      );

      final postNoShow = harness.store.fetchUserProfile('client-1');
      expect(postNoShow.balanceCents, lessThan(postCancel.balanceCents));
    });

    test('blocks and unblocks client requests via balance adjustments', () async {
      final harness = WorkflowTestHarness(
        seedNow: DateTime(2024, 6, 1, 8),
      );

      final initialAllowed =
          await harness.canClientRequestTripUseCase.execute('client-2');
      expect(initialAllowed, isTrue);

      await harness.updateClientBalanceUseCase.execute(
        const UpdateClientBalanceRequest(
          clientId: 'client-2',
          deltaCents: -2500,
          reason: 'Debt test',
        ),
      );
      final blocked =
          await harness.canClientRequestTripUseCase.execute('client-2');
      expect(blocked, isFalse);

      await harness.updateClientBalanceUseCase.execute(
        const UpdateClientBalanceRequest(
          clientId: 'client-2',
          deltaCents: 1500,
          reason: 'Debt recovery',
        ),
      );
      final unblocked =
          await harness.canClientRequestTripUseCase.execute('client-2');
      expect(unblocked, isTrue);
    });
  });
}
