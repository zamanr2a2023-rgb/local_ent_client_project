import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../repositories/onboarding_repository.dart';
import '../usecases/complete_onboarding.dart';
import '../usecases/get_onboarding_status.dart';
import '../usecases/reset_onboarding.dart';

final onboardingRepositoryProvider = Provider<OnboardingRepository>((ref) {
  throw UnimplementedError('OnboardingRepository deve ser fornecido.');
});

final getOnboardingStatusProvider = Provider<GetOnboardingStatus>((ref) {
  return GetOnboardingStatus(ref.watch(onboardingRepositoryProvider));
});

final completeOnboardingProvider = Provider<CompleteOnboarding>((ref) {
  return CompleteOnboarding(ref.watch(onboardingRepositoryProvider));
});

final resetOnboardingProvider = Provider<ResetOnboarding>((ref) {
  return ResetOnboarding(ref.watch(onboardingRepositoryProvider));
});
