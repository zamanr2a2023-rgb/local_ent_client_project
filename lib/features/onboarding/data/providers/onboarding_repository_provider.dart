import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/repositories/onboarding_repository.dart';
import '../repositories/onboarding_repository_impl.dart';

final onboardingRepositoryImplementationProvider =
    Provider<OnboardingRepository>((ref) {
      return OnboardingRepositoryImpl();
    });
