import 'package:flutter_test/flutter_test.dart';

import 'package:local_transport/features/admin/domain/entities/report_period.dart';
import 'package:local_transport/features/admin/domain/entities/trips_report_grouping.dart';
import 'package:local_transport/features/admin/domain/entities/trips_report_request.dart';
import 'package:local_transport/features/admin/domain/use_cases/build_trips_report.dart';
import 'package:local_transport/features/admin/domain/repositories/admin_repository.dart';
import 'package:local_transport/features/fleet/domain/entities/vehicle.dart';
import 'package:local_transport/features/fleet/domain/repositories/fleet_repository.dart';
import 'package:local_transport/features/profiles/domain/entities/user_profile.dart';
import 'package:local_transport/features/profiles/domain/entities/driver_profile.dart';
import 'package:local_transport/features/profiles/domain/repositories/user_repository.dart';
import 'package:local_transport/features/trips/domain/entities/geo_point.dart';
import 'package:local_transport/features/trips/domain/entities/trip.dart';
import 'package:local_transport/features/trips/domain/entities/trip_status.dart';
import 'package:local_transport/features/auth/domain/entities/user_account.dart';
import 'package:local_transport/features/admin/domain/entities/trips_report_query.dart';
import 'package:local_transport/features/tariffs/domain/entities/tariff_config.dart';
import 'package:local_transport/features/tariffs/domain/entities/tariff_multipliers.dart';

void main() {
  group('BuildTripsReportUseCase', () {
    test('aggregates totals and groups by client', () async {
      final trips = _sampleTrips();
      final useCase = BuildTripsReportUseCase(
        adminRepository: _FakeAdminRepository(trips),
        userRepository: _FakeUserRepository(_sampleProfiles()),
        fleetRepository: _FakeFleetRepository(_sampleVehicles()),
      );

      final report = await useCase.execute(
        TripsReportRequest(
          period: _samplePeriod(),
          grouping: TripsReportGrouping.client,
        ),
      );

      expect(report.summary.tripsCount, 3);
      expect(report.summary.totalDurationSeconds, 1020);
      expect(report.summary.totalDistanceMeters, 3500);
      expect(report.summary.totalCostCents, 2100);
      expect(report.summary.totalDebtCents, 800);

      final clientA = report.rows.firstWhere((row) => row.id == 'client-a');
      final clientB = report.rows.firstWhere((row) => row.id == 'client-b');

      expect(clientA.metrics.tripsCount, 2);
      expect(clientA.metrics.totalDurationSeconds, 900);
      expect(clientA.metrics.totalDistanceMeters, 3000);
      expect(clientA.metrics.totalCostCents, 1700);
      expect(clientA.metrics.totalDebtCents, 0);

      expect(clientB.metrics.tripsCount, 1);
      expect(clientB.metrics.totalDurationSeconds, 120);
      expect(clientB.metrics.totalDistanceMeters, 500);
      expect(clientB.metrics.totalCostCents, 400);
      expect(clientB.metrics.totalDebtCents, 800);
    });

    test('supports grouping by driver and vehicle', () async {
      final trips = _sampleTrips();
      final useCase = BuildTripsReportUseCase(
        adminRepository: _FakeAdminRepository(trips),
        userRepository: _FakeUserRepository(_sampleProfiles()),
        fleetRepository: _FakeFleetRepository(_sampleVehicles()),
      );

      final driverReport = await useCase.execute(
        TripsReportRequest(
          period: _samplePeriod(),
          grouping: TripsReportGrouping.driver,
        ),
      );
      final vehicleReport = await useCase.execute(
        TripsReportRequest(
          period: _samplePeriod(),
          grouping: TripsReportGrouping.vehicle,
        ),
      );

      final driverA =
          driverReport.rows.firstWhere((row) => row.id == 'driver-a');
      final driverB =
          driverReport.rows.firstWhere((row) => row.id == 'driver-b');
      final driverUnassigned =
          driverReport.rows.firstWhere((row) => row.isUnassigned);

      expect(driverA.metrics.tripsCount, 1);
      expect(driverA.metrics.totalCostCents, 1000);
      expect(driverA.metrics.totalDebtCents, 0);

      expect(driverB.metrics.tripsCount, 1);
      expect(driverB.metrics.totalCostCents, 700);
      expect(driverB.metrics.totalDebtCents, 0);

      expect(driverUnassigned.metrics.tripsCount, 1);
      expect(driverUnassigned.metrics.totalCostCents, 400);
      expect(driverUnassigned.metrics.totalDebtCents, 800);

      final vehicleA =
          vehicleReport.rows.firstWhere((row) => row.id == 'vehicle-a');
      final vehicleUnassigned =
          vehicleReport.rows.firstWhere((row) => row.isUnassigned);

      expect(vehicleA.metrics.tripsCount, 2);
      expect(vehicleA.metrics.totalCostCents, 1700);
      expect(vehicleA.metrics.totalDebtCents, 0);

      expect(vehicleUnassigned.metrics.tripsCount, 1);
      expect(vehicleUnassigned.metrics.totalCostCents, 400);
      expect(vehicleUnassigned.metrics.totalDebtCents, 800);
    });
  });
}

ReportPeriod _samplePeriod() {
  return ReportPeriod(
    start: DateTime(2024, 1, 1),
    end: DateTime(2024, 1, 31),
  );
}

List<UserProfile> _sampleProfiles() {
  return const [
    UserProfile(
      id: 'client-a',
      role: UserRole.client,
      displayName: 'Client A',
      balanceCents: 500,
      debtLimitCents: -2000,
    ),
    UserProfile(
      id: 'client-b',
      role: UserRole.client,
      displayName: 'Client B',
      balanceCents: -800,
      debtLimitCents: -2000,
    ),
    UserProfile(
      id: 'driver-a',
      role: UserRole.driver,
      displayName: 'Driver A',
      balanceCents: 0,
      debtLimitCents: -2000,
    ),
    UserProfile(
      id: 'driver-b',
      role: UserRole.driver,
      displayName: 'Driver B',
      balanceCents: 0,
      debtLimitCents: -2000,
    ),
  ];
}

List<Vehicle> _sampleVehicles() {
  return const [
    Vehicle(
      id: 'vehicle-a',
      licensePlate: 'AA-00-AA',
      make: 'Local Motors',
      model: 'Sedan',
      color: 'Branco',
      capacity: 4,
    ),
  ];
}

List<Trip> _sampleTrips() {
  return [
    Trip(
      id: 'trip-1',
      riderId: 'client-a',
      driverId: 'driver-a',
      vehicleId: 'vehicle-a',
      status: TripStatus.finalized,
      requestedAt: DateTime(2024, 1, 5),
      updatedAt: DateTime(2024, 1, 5),
      pickup: const GeoPoint(latitude: 0, longitude: 0),
      dropoff: const GeoPoint(latitude: 1, longitude: 1),
      actualFareCents: 1000,
      tripDurationSeconds: 600,
      tripDistanceMeters: 2000,
    ),
    Trip(
      id: 'trip-2',
      riderId: 'client-a',
      driverId: 'driver-b',
      vehicleId: 'vehicle-a',
      status: TripStatus.finalized,
      requestedAt: DateTime(2024, 1, 6),
      updatedAt: DateTime(2024, 1, 6),
      pickup: const GeoPoint(latitude: 0, longitude: 0),
      dropoff: const GeoPoint(latitude: 1, longitude: 1),
      actualFareCents: 700,
      tripDurationSeconds: 300,
      tripDistanceMeters: 1000,
    ),
    Trip(
      id: 'trip-3',
      riderId: 'client-b',
      status: TripStatus.finalized,
      requestedAt: DateTime(2024, 1, 7),
      updatedAt: DateTime(2024, 1, 7),
      pickup: const GeoPoint(latitude: 0, longitude: 0),
      dropoff: const GeoPoint(latitude: 1, longitude: 1),
      estimatedFareCents: 400,
      tripDurationSeconds: 120,
      tripDistanceMeters: 500,
    ),
  ];
}

class _FakeAdminRepository implements AdminRepository {
  _FakeAdminRepository(this._trips);

  final List<Trip> _trips;

  @override
  Future<List<Trip>> fetchTripsReport({required TripsReportQuery query}) async {
    return _trips;
  }

  @override
  Future<void> assignDriverToVehicle({
    required String driverId,
    required String? vehicleId,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<void> updateClientBalance({
    required String clientId,
    required int deltaCents,
    required String reason,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<void> updateTariffConfig({required TariffConfig tariffConfig}) {
    throw UnimplementedError();
  }

  @override
  Future<void> updateTariffMultipliers({
    required TariffMultipliers multipliers,
  }) {
    throw UnimplementedError();
  }
}

class _FakeUserRepository implements UserRepository {
  _FakeUserRepository(this._profiles);

  final List<UserProfile> _profiles;

  @override
  Future<UserProfile> fetchUserProfile({required String userId}) async {
    return _profiles.firstWhere((profile) => profile.id == userId);
  }

  @override
  Future<List<UserProfile>> fetchUserProfiles() async {
    return _profiles;
  }

  @override
  Future<UserProfile> updateClientBalance({
    required String clientId,
    required int deltaCents,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<DriverProfile> fetchDriverProfile({required String driverId}) {
    throw UnimplementedError();
  }

  @override
  Future<DriverProfile> updateDriverProfile({required DriverProfile profile}) {
    throw UnimplementedError();
  }

  @override
  Stream<List<DriverProfile>> watchDriverProfiles() {
    throw UnimplementedError();
  }
}

class _FakeFleetRepository implements FleetRepository {
  _FakeFleetRepository(this._vehicles);

  final List<Vehicle> _vehicles;

  @override
  Future<Vehicle> fetchVehicle({required String vehicleId}) async {
    return _vehicles.firstWhere((vehicle) => vehicle.id == vehicleId);
  }

  @override
  Future<List<Vehicle>> fetchVehicles() async {
    return _vehicles;
  }
}
