import '../entities/onboarding_status.dart';

abstract class OnboardingRepository {
  Future<OnboardingStatus> fetchStatus();
}
