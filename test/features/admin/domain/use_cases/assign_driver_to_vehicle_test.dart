import 'package:flutter_test/flutter_test.dart';
import 'package:local_transport/features/admin/domain/repositories/admin_repository.dart';
import 'package:local_transport/features/admin/domain/use_cases/assign_driver_to_vehicle.dart';
import 'package:local_transport/features/profiles/domain/entities/driver_profile.dart';
import 'package:local_transport/features/profiles/domain/entities/user_profile.dart';
import 'package:local_transport/features/profiles/domain/repositories/user_repository.dart';
import 'package:local_transport/features/trips/domain/entities/trip.dart';
import 'package:local_transport/features/tariffs/domain/entities/tariff_config.dart';
import 'package:local_transport/features/tariffs/domain/entities/tariff_multipliers.dart';
import 'package:local_transport/features/admin/domain/entities/trips_report_query.dart';

class FakeAdminRepository implements AdminRepository {
  bool called = false;
  String? driverId;
  String? vehicleId;

  @override
  Future<void> updateClientBalance({
    required String clientId,
    required int deltaCents,
    required String reason,
  }) async {
    throw UnimplementedError();
  }

  @override
  Future<void> assignDriverToVehicle({
    required String driverId,
    required String? vehicleId,
  }) async {
    called = true;
    this.driverId = driverId;
    this.vehicleId = vehicleId;
  }

  @override
  Future<void> updateTariffConfig({required TariffConfig tariffConfig}) async {
    throw UnimplementedError();
  }

  @override
  Future<void> updateTariffMultipliers({
    required TariffMultipliers multipliers,
  }) async {
    throw UnimplementedError();
  }

  @override
  Future<List<Trip>> fetchTripsReport({required TripsReportQuery query}) async {
    throw UnimplementedError();
  }
}

class FakeUserRepository implements UserRepository {
  FakeUserRepository(this.driverProfile);

  DriverProfile driverProfile;

  @override
  Future<UserProfile> fetchUserProfile({required String userId}) async {
    throw UnimplementedError();
  }

  @override
  Future<List<UserProfile>> fetchUserProfiles() async {
    throw UnimplementedError();
  }

  @override
  Future<UserProfile> updateClientBalance({
    required String clientId,
    required int deltaCents,
  }) async {
    throw UnimplementedError();
  }

  @override
  Future<DriverProfile> fetchDriverProfile({required String driverId}) async {
    return driverProfile;
  }

  @override
  Future<DriverProfile> updateDriverProfile({
    required DriverProfile profile,
  }) async {
    throw UnimplementedError();
  }

  @override
  Stream<List<DriverProfile>> watchDriverProfiles() {
    throw UnimplementedError();
  }
}

void main() {
  group('AssignDriverToVehicleUseCase', () {
    test('assigns driver when no active trip', () async {
      final adminRepository = FakeAdminRepository();
      final userRepository = FakeUserRepository(
        const DriverProfile(
          userId: 'driver-1',
          availability: DriverAvailability.online,
          currentVehicleId: null,
        ),
      );
      final useCase = AssignDriverToVehicleUseCase(
        adminRepository,
        userRepository,
      );

      await useCase.execute(
        const AssignDriverToVehicleRequest(
          driverId: 'driver-1',
          vehicleId: 'vehicle-1',
        ),
      );

      expect(adminRepository.called, true);
      expect(adminRepository.driverId, 'driver-1');
      expect(adminRepository.vehicleId, 'vehicle-1');
    });

    test('blocks assignment when driver has active trip', () async {
      final adminRepository = FakeAdminRepository();
      final userRepository = FakeUserRepository(
        const DriverProfile(
          userId: 'driver-1',
          availability: DriverAvailability.busy,
          currentVehicleId: 'vehicle-2',
          activeTripId: 'trip-1',
        ),
      );
      final useCase = AssignDriverToVehicleUseCase(
        adminRepository,
        userRepository,
      );

      await expectLater(
        () => useCase.execute(
          const AssignDriverToVehicleRequest(
            driverId: 'driver-1',
            vehicleId: 'vehicle-1',
          ),
        ),
        throwsA(isA<DriverAssignmentNotAllowedException>()),
      );
      expect(adminRepository.called, false);
    });
  });
}
