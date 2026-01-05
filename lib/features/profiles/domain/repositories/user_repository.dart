import '../entities/driver_profile.dart';
import '../entities/user_profile.dart';

abstract class UserRepository {
  Future<UserProfile> fetchUserProfile({
    required String userId,
  });

  Future<List<UserProfile>> fetchUserProfiles();

  Future<UserProfile> updateClientBalance({
    required String clientId,
    required int deltaCents,
  });

  Future<DriverProfile> fetchDriverProfile({
    required String driverId,
  });

  Future<DriverProfile> updateDriverProfile({
    required DriverProfile profile,
  });

  Stream<List<DriverProfile>> watchDriverProfiles();
}
