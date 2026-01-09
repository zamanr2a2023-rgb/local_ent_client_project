import 'package:flutter_test/flutter_test.dart';
import 'package:local_transport/core/time/clock.dart';
import 'package:local_transport/features/reservations/domain/entities/reservation.dart';
import 'package:local_transport/features/reservations/domain/entities/reservation_availability.dart';
import 'package:local_transport/features/reservations/domain/repositories/reservations_repository.dart';
import 'package:local_transport/features/reservations/domain/use_cases/run_reservation_dispatcher.dart';
import 'package:local_transport/features/trips/domain/entities/geo_point.dart';
import 'package:local_transport/features/trips/domain/entities/trip.dart';
import 'package:local_transport/features/trips/domain/entities/trip_status.dart';
import 'package:local_transport/features/trips/domain/entities/driver_response.dart';
import 'package:local_transport/features/trips/domain/repositories/trips_repository.dart';

class FixedClock implements Clock {
  FixedClock(this._now);

  final DateTime _now;

  @override
  DateTime now() => _now;
}

class FakeTripsRepository implements TripsRepository {
  FakeTripsRepository({this.assignThrows = false});

  bool assignThrows;
  bool createCalled = false;
  bool assignCalled = false;
  Trip? createdTrip;

  @override
  Future<Trip> fetchTrip({required String tripId}) async {
    throw UnimplementedError();
  }

  @override
  Future<Trip> createImmediateTripRequest({
    required String clientId,
    required GeoPoint pickup,
    required GeoPoint destination,
  }) async {
    createCalled = true;
    createdTrip = Trip(
      id: 'trip-1',
      riderId: clientId,
      status: TripStatus.requested,
      requestedAt: DateTime(2024, 6, 1, 5),
      updatedAt: DateTime(2024, 6, 1, 5),
      pickup: pickup,
      dropoff: destination,
    );
    return createdTrip!;
  }

  @override
  Future<Trip> assignDriver({required String tripId}) async {
    assignCalled = true;
    if (assignThrows) {
      throw StateError('No drivers available.');
    }
    return createdTrip!.copyWith(status: TripStatus.assigned);
  }

  @override
  Future<Trip> cancelTrip({
    required String tripId,
    required TripStatus status,
    int? cancellationFeeCents,
    String? cancellationReason,
    String? cancellationNote,
  }) async {
    throw UnimplementedError();
  }

  @override
  Future<Trip> driverRespond({
    required String tripId,
    required DriverResponse response,
  }) async {
    throw UnimplementedError();
  }

  @override
  Future<Trip> updateTripStatus({
    required String tripId,
    required TripStatus nextStatus,
  }) async {
    throw UnimplementedError();
  }

  @override
  Stream<Trip> watchTrip({required String tripId}) {
    throw UnimplementedError();
  }

  @override
  Stream<List<Trip>> watchDriverInbox({required String driverId}) {
    throw UnimplementedError();
  }

  @override
  Future<List<Trip>> fetchTrips() async {
    throw UnimplementedError();
  }

  @override
  Future<Trip> requestExtension({required String tripId}) async {
    throw UnimplementedError();
  }

  @override
  Future<Trip> respondToExtension({
    required String tripId,
    required bool accepted,
  }) async {
    throw UnimplementedError();
  }

  @override
  Future<Trip> markNoShow({
    required String tripId,
    required int feeCents,
  }) async {
    throw UnimplementedError();
  }
}

class FakeReservationsRepository implements ReservationsRepository {
  FakeReservationsRepository({required this.reservations});

  final List<Reservation> reservations;
  final List<Reservation> updatedReservations = [];

  @override
  Future<List<Reservation>> dispatchDueReservations({
    required DateTime now,
  }) async {
    return reservations;
  }

  @override
  Future<Reservation> updateReservation(Reservation reservation) async {
    updatedReservations.add(reservation);
    return reservation;
  }

  @override
  Future<ReservationAvailability> checkAvailability({
    required DateTime scheduledAt,
  }) async {
    throw UnimplementedError();
  }

  @override
  Future<Reservation> createReservation({
    required String clientId,
    required DateTime scheduledAt,
    required GeoPoint pickup,
    required GeoPoint destination,
    String? notes,
  }) async {
    throw UnimplementedError();
  }

  @override
  Future<List<Reservation>> fetchReservations({
    required String clientId,
  }) async {
    throw UnimplementedError();
  }
}

void main() {
  group('RunReservationDispatcherUseCase', () {
    test('does not dispatch before 05:00', () async {
      final reservation = Reservation(
        id: 'reservation-1',
        riderId: 'client-1',
        scheduledAt: DateTime(2024, 6, 1, 5, 30),
        pickup: const GeoPoint(latitude: 38.7223, longitude: -9.1393),
        dropoff: const GeoPoint(latitude: 38.7369, longitude: -9.1427),
      );
      final clock = FixedClock(DateTime(2024, 6, 1, 4, 59));
      final reservationsRepository =
          FakeReservationsRepository(reservations: [reservation]);
      final tripsRepository = FakeTripsRepository();
      final useCase = RunReservationDispatcherUseCase(
        reservationsRepository,
        tripsRepository,
        clock,
      );

      await useCase.execute();

      expect(tripsRepository.createCalled, isFalse);
      expect(reservationsRepository.updatedReservations, isEmpty);
    });

    test('marks reservation failed when assignment fails', () async {
      final reservation = Reservation(
        id: 'reservation-2',
        riderId: 'client-1',
        scheduledAt: DateTime(2024, 6, 1, 5, 10),
        pickup: const GeoPoint(latitude: 38.7223, longitude: -9.1393),
        dropoff: const GeoPoint(latitude: 38.7369, longitude: -9.1427),
      );
      final clock = FixedClock(DateTime(2024, 6, 1, 5, 15));
      final reservationsRepository =
          FakeReservationsRepository(reservations: [reservation]);
      final tripsRepository = FakeTripsRepository(assignThrows: true);
      final useCase = RunReservationDispatcherUseCase(
        reservationsRepository,
        tripsRepository,
        clock,
      );

      await useCase.execute();

      expect(tripsRepository.createCalled, isTrue);
      expect(tripsRepository.assignCalled, isTrue);
      expect(reservationsRepository.updatedReservations.single.status,
          ReservationStatus.failed);
    });
  });
}
