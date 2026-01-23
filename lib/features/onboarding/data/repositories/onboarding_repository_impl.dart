import 'dart:developer' as developer;

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/onboarding_status.dart';
import '../../domain/repositories/onboarding_repository.dart';

class OnboardingRepositoryImpl implements OnboardingRepository {
  static const String _onboardingKey = 'onboardingComplete';

  @override
  Future<OnboardingStatus> fetchStatus() async {
    developer.log(
      'A carregar estado de onboarding.',
      name: 'OnboardingRepositoryImpl',
    );
    final preferences = await SharedPreferences.getInstance();
    final isComplete = preferences.getBool(_onboardingKey) ?? false;
    developer.log(
      'Estado de onboarding lido (completo=$isComplete).',
      name: 'OnboardingRepositoryImpl',
    );
    return OnboardingStatus(isComplete: isComplete);
  }

  @override
  Future<void> completeOnboarding() async {
    developer.log(
      'A marcar onboarding como completo.',
      name: 'OnboardingRepositoryImpl',
    );
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_onboardingKey, true);
  }

  @override
  Future<void> resetOnboarding() async {
    developer.log(
      'A repor estado de onboarding.',
      name: 'OnboardingRepositoryImpl',
    );
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_onboardingKey, false);
  }
}
