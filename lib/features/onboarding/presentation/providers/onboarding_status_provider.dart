import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/onboarding_status.dart';
import '../../application/providers/onboarding_domain_providers.dart';

final onboardingStatusProvider = FutureProvider<OnboardingStatus>((ref) {
  developer.log(
    'A obter estado de onboarding.',
    name: 'OnboardingStatusProvider',
  );
  return ref.watch(getOnboardingStatusProvider)();
});
