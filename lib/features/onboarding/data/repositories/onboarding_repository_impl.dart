import 'dart:developer' as developer;

import '../../domain/entities/onboarding_status.dart';
import '../../domain/repositories/onboarding_repository.dart';

class OnboardingRepositoryImpl implements OnboardingRepository {
  @override
  Future<OnboardingStatus> fetchStatus() async {
    developer.log(
      'A carregar estado de integração.',
      name: 'OnboardingRepositoryImpl',
    );
    return const OnboardingStatus(isAvailable: true);
  }
}
