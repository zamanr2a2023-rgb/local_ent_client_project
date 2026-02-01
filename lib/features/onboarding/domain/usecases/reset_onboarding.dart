import '../repositories/onboarding_repository.dart';

class ResetOnboarding {
  final OnboardingRepository repository;

  const ResetOnboarding(this.repository);

  Future<void> call() {
    return repository.resetOnboarding();
  }
}
