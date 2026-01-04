import '../../../profiles/domain/entities/user_profile.dart';

abstract class BalanceRepository {
  Future<UserProfile> fetchClientProfile({
    required String clientId,
  });

  Future<void> applyCharge({
    required String tripId,
    required int amountCents,
  });
}
