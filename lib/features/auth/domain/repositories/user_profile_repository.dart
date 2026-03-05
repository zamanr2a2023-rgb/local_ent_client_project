import '../../../../core/domain/value_objects/money.dart';
import '../entities/user_profile.dart';

abstract class UserProfileRepository {
  Future<UserProfile?> fetchProfile(String uid);

  Future<void> createProfile(UserProfile profile);

  Future<void> updateUiCurrency({
    required String uid,
    required CurrencyCode uiCurrency,
  });
}
