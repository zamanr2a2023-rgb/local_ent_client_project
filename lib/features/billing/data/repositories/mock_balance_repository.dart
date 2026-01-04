import 'dart:developer';

import '../../domain/repositories/balance_repository.dart';
import '../../../profiles/domain/entities/user_profile.dart';
import '../../../shared/data/mock_data_store.dart';

class MockBalanceRepository implements BalanceRepository {
  MockBalanceRepository(this._store);

  final MockDataStore _store;

  @override
  Future<UserProfile> fetchClientProfile({
    required String clientId,
  }) async {
    log('Fetching client balance for clientId=$clientId.',
        name: 'MockBalanceRepository');
    return _store.fetchUserProfile(clientId);
  }

  @override
  Future<void> applyCharge({
    required String tripId,
    required int amountCents,
  }) async {
    log(
      'Applying charge for tripId=$tripId, amountCents=$amountCents.',
      name: 'MockBalanceRepository',
    );
    final trip = _store.fetchTrip(tripId);
    final riderProfile = _store.fetchUserProfile(trip.riderId);
    final updatedProfile = riderProfile.copyWith(
      balanceCents: riderProfile.balanceCents - amountCents,
    );
    _store.updateUserProfile(updatedProfile);
  }
}
