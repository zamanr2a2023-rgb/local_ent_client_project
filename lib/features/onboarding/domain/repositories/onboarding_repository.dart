import '../entities/onboarding_status.dart';

abstract class OnboardingRepository {
  Future<OnboardingStatus> fetchStatus();

  Future<void> completeOnboarding();

  Future<void> resetOnboarding();
}
