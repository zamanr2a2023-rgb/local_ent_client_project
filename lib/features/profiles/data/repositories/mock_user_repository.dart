import 'dart:developer';

import '../../domain/entities/driver_profile.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/user_repository.dart';
import '../../../shared/data/mock_data_store.dart';

class MockUserRepository implements UserRepository {
  MockUserRepository(this._store);

  final MockDataStore _store;

  @override
  Future<UserProfile> fetchUserProfile({
    required String userId,
  }) async {
    log('Fetching user profile for userId=$userId.',
        name: 'MockUserRepository');
    return _store.fetchUserProfile(userId);
  }

  @override
  Future<List<UserProfile>> fetchUserProfiles() async {
    log('Fetching all user profiles.', name: 'MockUserRepository');
    return _store.fetchUserProfiles();
  }

  @override
  Future<UserProfile> updateClientBalance({
    required String clientId,
    required int deltaCents,
  }) async {
    log(
      'Updating balance for clientId=$clientId, deltaCents=$deltaCents.',
      name: 'MockUserRepository',
    );
    final profile = _store.fetchUserProfile(clientId);
    final updated = profile.copyWith(
      balanceCents: profile.balanceCents + deltaCents,
    );
    return _store.updateUserProfile(updated);
  }

  @override
  Future<DriverProfile> fetchDriverProfile({
    required String driverId,
  }) async {
    log('Fetching driver profile for driverId=$driverId.',
        name: 'MockUserRepository');
    return _store.fetchDriverProfile(driverId);
  }

  @override
  Future<DriverProfile> updateDriverProfile({
    required DriverProfile profile,
  }) async {
    log(
      'Updating driver profile for driverId=${profile.userId}, '
      'availability=${profile.availability.name}.',
      name: 'MockUserRepository',
    );
    return _store.updateDriverProfile(profile);
  }

  @override
  Stream<List<DriverProfile>> watchDriverProfiles() {
    log('Driver profiles watch started.', name: 'MockUserRepository');
    return _store.watchDriverProfiles();
  }
}
