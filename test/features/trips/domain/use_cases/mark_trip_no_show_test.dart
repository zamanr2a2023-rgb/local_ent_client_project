import 'package:flutter_test/flutter_test.dart';
import 'package:local_transport/core/time/clock.dart';
import 'package:local_transport/features/audit/domain/entities/audit_log_entry.dart';
import 'package:local_transport/features/audit/domain/repositories/audit_repository.dart';
import 'package:local_transport/features/billing/domain/repositories/balance_repository.dart';
import 'package:local_transport/features/tariffs/domain/entities/tariff_config.dart';
import 'package:local_transport/features/tariffs/domain/entities/tariff_multipliers.dart';
import 'package:local_transport/features/tariffs/domain/repositories/tariff_repository.dart';
import 'package:local_transport/features/trips/domain/entities/driver_response.dart';
import 'package:local_transport/features/trips/domain/entities/geo_point.dart';
import 'package:local_transport/features/trips/domain/entities/trip.dart';
import 'package:local_transport/features/trips/domain/entities/trip_status.dart';
import 'package:local_transport/features/trips/domain/repositories/trips_repository.dart';
import 'package:local_transport/features/trips/domain/use_cases/mark_trip_no_show.dart';
import 'package:local_transport/features/trips/domain/use_cases/trip_no_show_exceptions.dart';
import 'package:local_transport/features/profiles/domain/entities/user_profile.dart';

class FixedClock implements Clock {
  FixedClock(this._now);

  final DateTime _now;

  @override
  DateTime now() => _now;
}

class FakeTripsRepository implements TripsRepository {
  FakeTripsRepository(this.trip);

  Trip trip;
  Trip? noShowTrip;
  bool markCalled = false;

  @override
  Future<Trip> fetchTrip({required String tripId}) async {
    return trip;
  }

  @override
  Future<Trip> markNoShow({
    required String tripId,
    required int feeCents,
  }) async {
    markCalled = true;
    noShowTrip = trip.copyWith(
      status: TripStatus.noShow,
      actualFareCents: feeCents,
    );
    return noShowTrip!;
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
  Future<Trip> createImmediateTripRequest({
    required String clientId,
    required GeoPoint pickup,
    required GeoPoint destination,
  }) async {
    throw UnimplementedError();
  }

  @override
  Future<Trip> assignDriver({required String tripId}) async {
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
  Future<List<Trip>> fetchTrips() async {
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
}

class FakeTariffRepository implements TariffRepository {
  FakeTariffRepository(this.config);

  TariffConfig config;

  @override
  Future<TariffConfig> fetchTariffConfig() async => config;

  @override
  Stream<TariffConfig> watchTariffConfig() {
    throw UnimplementedError();
  }

  @override
  Future<TariffMultipliers> fetchTariffMultipliers() async {
    throw UnimplementedError();
  }

  @override
  Stream<TariffMultipliers> watchTariffMultipliers() {
    throw UnimplementedError();
  }
}

class FakeBalanceRepository implements BalanceRepository {
  int? appliedChargeCents;

  @override
  Future<UserProfile> fetchClientProfile({required String clientId}) async {
    throw UnimplementedError();
  }

  @override
  Future<void> applyCharge({
    required String tripId,
    required int amountCents,
  }) async {
    appliedChargeCents = amountCents;
  }
}

class FakeAuditRepository implements AuditRepository {
  AuditLogEntry? entry;

  @override
  Stream<List<AuditLogEntry>> watchAuditLog() {
    throw UnimplementedError();
  }

  @override
  Future<void> appendEntry(AuditLogEntry entry) async {
    this.entry = entry;
  }
}

void main() {
  group('MarkTripNoShowUseCase', () {
    test('marks no-show after waiting threshold', () async {
      final trip = Trip(
        id: 'trip-1',
        riderId: 'client-1',
        status: TripStatus.arrived,
        requestedAt: DateTime(2024, 6, 1, 8),
        updatedAt: DateTime(2024, 6, 1, 8),
        pickup: const GeoPoint(latitude: 38.7223, longitude: -9.1393),
        dropoff: const GeoPoint(latitude: 38.7369, longitude: -9.1427),
      );
      final config = TariffConfig(
        id: 'tariff-1',
        baseFareCents: 300,
        perKilometerCents: 120,
        perMinuteCents: 35,
        waitingPerMinuteCents: 25,
        penaltyCents: 150,
        minimumFareCents: 450,
        cancellationFeeCents: 250,
        cancellationFeeBeforeArrivalCents: 0,
        cancellationFeeAfterArrivalCents: 250,
        noShowWaitingThresholdMinutes: 5,
        noShowFeeCents: 400,
        currencyCode: 'EUR',
      );
      final tripsRepository = FakeTripsRepository(trip);
      final balanceRepository = FakeBalanceRepository();
      final auditRepository = FakeAuditRepository();
      final useCase = MarkTripNoShowUseCase(
        tripsRepository,
        FakeTariffRepository(config),
        balanceRepository,
        auditRepository,
        FixedClock(DateTime(2024, 6, 1, 8, 8)),
      );

      final updated = await useCase.execute(
        const MarkTripNoShowRequest(
          tripId: 'trip-1',
          driverId: 'driver-1',
        ),
      );

      expect(updated.status, TripStatus.noShow);
      expect(updated.actualFareCents, 400);
      expect(balanceRepository.appliedChargeCents, 400);
      expect(auditRepository.entry?.action, 'trip_no_show');
    });

    test('throws before waiting threshold', () async {
      final trip = Trip(
        id: 'trip-2',
        riderId: 'client-2',
        status: TripStatus.arrived,
        requestedAt: DateTime(2024, 6, 1, 8),
        updatedAt: DateTime(2024, 6, 1, 8),
        pickup: const GeoPoint(latitude: 38.7223, longitude: -9.1393),
        dropoff: const GeoPoint(latitude: 38.7369, longitude: -9.1427),
      );
      final config = TariffConfig(
        id: 'tariff-2',
        baseFareCents: 300,
        perKilometerCents: 120,
        perMinuteCents: 35,
        waitingPerMinuteCents: 25,
        penaltyCents: 150,
        minimumFareCents: 450,
        cancellationFeeCents: 250,
        cancellationFeeBeforeArrivalCents: 0,
        cancellationFeeAfterArrivalCents: 250,
        noShowWaitingThresholdMinutes: 5,
        noShowFeeCents: 400,
        currencyCode: 'EUR',
      );
      final tripsRepository = FakeTripsRepository(trip);
      final balanceRepository = FakeBalanceRepository();
      final auditRepository = FakeAuditRepository();
      final useCase = MarkTripNoShowUseCase(
        tripsRepository,
        FakeTariffRepository(config),
        balanceRepository,
        auditRepository,
        FixedClock(DateTime(2024, 6, 1, 8, 3)),
      );

      await expectLater(
        () => useCase.execute(
          const MarkTripNoShowRequest(
            tripId: 'trip-2',
            driverId: 'driver-2',
          ),
        ),
        throwsA(isA<TripNoShowNotAllowedException>()),
      );
      expect(tripsRepository.markCalled, false);
      expect(balanceRepository.appliedChargeCents, isNull);
    });
  });
}
