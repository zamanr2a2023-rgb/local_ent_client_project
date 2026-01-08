import 'package:flutter_test/flutter_test.dart';
import 'package:local_transport/core/time/clock.dart';
import 'package:local_transport/features/reservations/domain/entities/reservation.dart';
import 'package:local_transport/features/reservations/domain/entities/reservation_availability.dart';
import 'package:local_transport/features/reservations/domain/repositories/reservations_repository.dart';
import 'package:local_transport/features/reservations/domain/use_cases/create_reservation.dart';
import 'package:local_transport/features/trips/domain/entities/geo_point.dart';

class FixedClock implements Clock {
  FixedClock(this._now);

  final DateTime _now;

  @override
  DateTime now() => _now;
}

class FakeReservationsRepository implements ReservationsRepository {
  FakeReservationsRepository({
    required this.availability,
  });

  ReservationAvailability availability;
  bool createCalled = false;

  @override
  Future<ReservationAvailability> checkAvailability({
    required DateTime scheduledAt,
  }) async {
    return availability;
  }

  @override
  Future<Reservation> updateReservation(Reservation reservation) async {
    return reservation;
  }

  @override
  Future<Reservation> createReservation({
    required String clientId,
    required DateTime scheduledAt,
    required GeoPoint pickup,
    required GeoPoint destination,
    String? notes,
  }) async {
    createCalled = true;
    return Reservation(
      id: 'reservation-1',
      riderId: clientId,
      scheduledAt: scheduledAt,
      pickup: pickup,
      dropoff: destination,
      notes: notes,
    );
  }

  @override
  Future<List<Reservation>> dispatchDueReservations({
    required DateTime now,
  }) async {
    return [];
  }

  @override
  Future<List<Reservation>> fetchReservations({
    required String clientId,
  }) async {
    return [];
  }
}

void main() {
  group('CreateReservationUseCase', () {
    test('rejects past scheduled times', () async {
      final repository = FakeReservationsRepository(
        availability: const ReservationAvailability(
          driverAvailable: true,
          vehicleAvailable: true,
        ),
      );
      final clock = FixedClock(DateTime(2024, 6, 1, 10));
      final useCase = CreateReservationUseCase(repository, clock);

      await expectLater(
        useCase.execute(
          CreateReservationRequest(
            clientId: 'client-1',
            scheduledAt: DateTime(2024, 6, 1, 9, 30),
            pickup: const GeoPoint(latitude: 38.7223, longitude: -9.1393),
            destination: const GeoPoint(latitude: 38.7369, longitude: -9.1427),
          ),
        ),
        throwsA(
          isA<ReservationValidationException>().having(
            (error) => error.reason,
            'reason',
            ReservationValidationFailure.pastTime,
          ),
        ),
      );

      expect(repository.createCalled, isFalse);
    });

    test('rejects when drivers are unavailable', () async {
      final repository = FakeReservationsRepository(
        availability: const ReservationAvailability(
          driverAvailable: false,
          vehicleAvailable: true,
        ),
      );
      final clock = FixedClock(DateTime(2024, 6, 1, 10));
      final useCase = CreateReservationUseCase(repository, clock);

      await expectLater(
        useCase.execute(
          CreateReservationRequest(
            clientId: 'client-2',
            scheduledAt: DateTime(2024, 6, 1, 11),
            pickup: const GeoPoint(latitude: 38.7223, longitude: -9.1393),
            destination: const GeoPoint(latitude: 38.7369, longitude: -9.1427),
          ),
        ),
        throwsA(
          isA<ReservationValidationException>().having(
            (error) => error.reason,
            'reason',
            ReservationValidationFailure.driverUnavailable,
          ),
        ),
      );

      expect(repository.createCalled, isFalse);
    });
  });
}
