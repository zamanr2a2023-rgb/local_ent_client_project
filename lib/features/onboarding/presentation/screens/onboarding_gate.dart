import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_transport/l10n/app_localizations.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../app/ui/components/app_button.dart';
import '../models/onboarding_navigation_args.dart';
import '../providers/onboarding_status_provider.dart';

class OnboardingGate extends ConsumerWidget {
  const OnboardingGate({super.key, required this.nextRouteName});

  final String nextRouteName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final onboardingState = ref.watch(onboardingStatusProvider);

    return onboardingState.when(
      data: (status) {
        final routeName = status.isComplete ? nextRouteName : '/onboarding';
        developer.log(
          'A redirecionar onboarding para $routeName.',
          name: 'OnboardingGate',
        );
        WidgetsBinding.instance.addPostFrameCallback((_) {
          Navigator.of(context).pushNamedAndRemoveUntil(
            routeName,
            (route) => false,
            arguments: status.isComplete
                ? null
                : OnboardingNavigationArgs(nextRouteName: nextRouteName),
          );
        });
        return const _OnboardingLoadingState();
      },
      error: (error, stackTrace) {
        developer.log(
          'Erro ao obter estado de onboarding.',
          name: 'OnboardingGate',
          error: error,
          stackTrace: stackTrace,
        );
        return _OnboardingErrorState(
          onRetry: () => ref.invalidate(onboardingStatusProvider),
        );
      },
      loading: () => const _OnboardingLoadingState(),
    );
  }
}

class _OnboardingLoadingState extends StatelessWidget {
  const _OnboardingLoadingState();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.s24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: AppSpacing.s16),
                Text(
                  l10n.onboardingLoadingMessage,
                  style: AppTypography.body,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OnboardingErrorState extends StatelessWidget {
  const _OnboardingErrorState({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.onboardingErrorTitle,
                style: AppTypography.headline,
              ),
              const SizedBox(height: AppSpacing.s8),
              Text(
                l10n.onboardingErrorDescription,
                style: AppTypography.body,
              ),
              const SizedBox(height: AppSpacing.s24),
              AppPrimaryButton(
                label: l10n.onboardingErrorRetry,
                onPressed: onRetry,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
