import '../entities/onboarding_status.dart';
import '../repositories/onboarding_repository.dart';

class GetOnboardingStatus {
  final OnboardingRepository repository;

  const GetOnboardingStatus(this.repository);

  Future<OnboardingStatus> call() {
    return repository.fetchStatus();
  }
}
