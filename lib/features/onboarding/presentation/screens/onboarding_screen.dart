import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_transport/l10n/app_localizations.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/presentation/navigation/app_routes.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../app/ui/components/app_button.dart';
import '../models/onboarding_navigation_args.dart';
import '../providers/onboarding_status_provider.dart';
import '../../application/providers/onboarding_domain_providers.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  late final PageController _pageController;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _handlePrimaryAction(int totalPages) async {
    if (_currentPage < totalPages - 1) {
      await _pageController.nextPage(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
      return;
    }
    developer.log(
      'Onboarding concluído pelo utilizador.',
      name: 'OnboardingScreen',
    );
    await ref.read(completeOnboardingProvider)();
    ref.invalidate(onboardingStatusProvider);
    if (!mounted) {
      return;
    }
    unawaited(
      Navigator.of(
        context,
      ).pushNamedAndRemoveUntil(_nextRouteName(), (route) => false),
    );
  }

  Future<void> _handleBack() async {
    if (_currentPage == 0) {
      return;
    }
    await _pageController.previousPage(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final pages = <_OnboardingPageData>[
      _OnboardingPageData(
        title: l10n.onboardingRequestTripsTitle,
        description: l10n.onboardingRequestTripsDescription,
        icon: Icons.map_outlined,
      ),
      _OnboardingPageData(
        title: l10n.onboardingTrackDriverTitle,
        description: l10n.onboardingTrackDriverDescription,
        icon: Icons.navigation_outlined,
      ),
      _OnboardingPageData(
        title: l10n.onboardingBalanceTitle,
        description: l10n.onboardingBalanceDescription,
        icon: Icons.account_balance_wallet_outlined,
      ),
    ];

    final isLastPage = _currentPage == pages.length - 1;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.welcomeSheetTitle, style: AppTypography.title),
              const SizedBox(height: AppSpacing.s24),
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: pages.length,
                  onPageChanged: (index) {
                    setState(() => _currentPage = index);
                  },
                  itemBuilder: (context, index) {
                    return _OnboardingPage(data: pages[index]);
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.s24),
              _OnboardingIndicator(
                activeIndex: _currentPage,
                total: pages.length,
              ),
              const SizedBox(height: AppSpacing.s24),
              Row(
                children: [
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 150),
                      child: _currentPage == 0
                          ? const SizedBox.shrink()
                          : TextButton(
                              onPressed: _handleBack,
                              child: Text(
                                l10n.onboardingBackCta,
                                style: AppTypography.body.copyWith(
                                  color: AppColors.brand,
                                ),
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s12),
                  Expanded(
                    child: AppPrimaryButton(
                      label: isLastPage
                          ? l10n.onboardingFinishCta
                          : l10n.onboardingNextCta,
                      onPressed: () => _handlePrimaryAction(pages.length),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _nextRouteName() {
    final args =
        ModalRoute.of(context)?.settings.arguments as OnboardingNavigationArgs?;
    final routeName = args?.nextRouteName ?? AppRoutes.welcome;
    developer.log(
      'Destino pós-onboarding: $routeName.',
      name: 'OnboardingScreen',
    );
    return routeName;
  }
}

class _OnboardingPageData {
  final String title;
  final String description;
  final IconData icon;

  const _OnboardingPageData({
    required this.title,
    required this.description,
    required this.icon,
  });
}

class _OnboardingPage extends StatelessWidget {
  const _OnboardingPage({required this.data});

  final _OnboardingPageData data;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpacing.s16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppSpacing.s16),
          ),
          child: Icon(data.icon, color: AppColors.brand, size: AppSpacing.s48),
        ),
        const SizedBox(height: AppSpacing.s24),
        Text(data.title, style: AppTypography.display),
        const SizedBox(height: AppSpacing.s12),
        Text(data.description, style: AppTypography.body),
      ],
    );
  }
}

class _OnboardingIndicator extends StatelessWidget {
  const _OnboardingIndicator({required this.activeIndex, required this.total});

  final int activeIndex;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(total, (index) {
        final isActive = index == activeIndex;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.symmetric(horizontal: AppSpacing.s4),
          height: AppSpacing.s8,
          width: isActive ? AppSpacing.s24 : AppSpacing.s8,
          decoration: BoxDecoration(
            color: isActive ? AppColors.brand : AppColors.divider,
            borderRadius: BorderRadius.circular(AppSpacing.s8),
          ),
        );
      }),
    );
  }
}
