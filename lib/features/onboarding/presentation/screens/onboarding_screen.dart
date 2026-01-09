import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../app/l10n/app_localizations_ext.dart';
import '../../../../app/router/app_role.dart';
import '../../../../app/router/routes.dart';
import '../../../../app/theme/primitives/app_size_primitives.dart';
import '../../../../app/theme/radius.dart';
import '../../../../app/theme/semantic/app_spacing_semantics.dart';
import '../../../../app/widgets/app_button.dart';
import '../../../../app/widgets/app_card.dart';
import '../../../map/presentation/widgets/map_view.dart';

enum _OnboardingStep { welcome, locationRationale }

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.role});

  final AppRole role;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  _OnboardingStep _step = _OnboardingStep.welcome;

  final CameraPosition _cameraPosition = const CameraPosition(
    target: LatLng(14.9167, -23.5092),
    zoom: 12.5,
  );

  @override
  void initState() {
    super.initState();
    debugPrint('OnboardingScreen: initialized for role=${widget.role}');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: MapView(
              markers: const <Marker>{},
              cameraPosition: _cameraPosition,
              disabledPlaceholder: ColoredBox(
                color: theme.colorScheme.surface,
              ),
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    theme.colorScheme.surface.withValues(alpha: 0.1),
                    theme.colorScheme.surface.withValues(alpha: 0.35),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacingSemantics.inset.page),
              child: Column(
                children: [
                  const Spacer(),
                  AppCard(
                    padding: const EdgeInsets.all(AppSpacingSemantics.inset.page),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _OnboardingHeader(
                          step: _step,
                          backLabel: l10n.onboardingBackAction,
                          onBack: _handleBack,
                        ),
                        const SizedBox(height: AppSpacingSemantics.gap.section),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 250),
                          transitionBuilder: (child, animation) {
                            final slideAnimation = Tween<Offset>(
                              begin: const Offset(0, 0.06),
                              end: Offset.zero,
                            ).animate(animation);
                            return FadeTransition(
                              opacity: animation,
                              child: SlideTransition(
                                position: slideAnimation,
                                child: child,
                              ),
                            );
                          },
                          child: _step == _OnboardingStep.welcome
                              ? _WelcomeStep(
                                  title: l10n.onboardingWelcomeTitle,
                                  message: l10n.onboardingWelcomeMessage,
                                  primaryLabel: l10n.onboardingStartAction,
                                  onPrimary: _handleWelcomeContinue,
                                )
                              : _LocationRationaleStep(
                                  title: l10n.onboardingLocationTitle,
                                  message: l10n.onboardingLocationMessage,
                                  primaryLabel:
                                      l10n.onboardingLocationAllowAction,
                                  secondaryLabel:
                                      l10n.onboardingLocationSkipAction,
                                  onPrimary: () => _completeOnboarding(
                                    allowLocation: true,
                                  ),
                                  onSecondary: () => _completeOnboarding(
                                    allowLocation: false,
                                  ),
                                ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _handleWelcomeContinue() {
    debugPrint('OnboardingScreen: moving to location rationale step');
    setState(() {
      _step = _OnboardingStep.locationRationale;
    });
  }

  void _handleBack() {
    if (_step == _OnboardingStep.welcome) {
      return;
    }
    debugPrint('OnboardingScreen: returning to welcome step');
    setState(() {
      _step = _OnboardingStep.welcome;
    });
  }

  void _completeOnboarding({required bool allowLocation}) {
    final target = _routeForRole(widget.role);
    debugPrint(
      'OnboardingScreen: completed allowLocation=$allowLocation target=$target',
    );
    Navigator.of(context).pushReplacementNamed(target);
  }

  String _routeForRole(AppRole role) {
    return switch (role) {
      AppRole.guest => AppRoutes.login,
      AppRole.client => AppRoutes.login,
      AppRole.driver => AppRoutes.login,
      AppRole.admin => AppRoutes.login,
    };
  }
}

class _WelcomeStep extends StatelessWidget {
  const _WelcomeStep({
    required this.title,
    required this.message,
    required this.primaryLabel,
    required this.onPrimary,
  });

  final String title;
  final String message;
  final String primaryLabel;
  final VoidCallback onPrimary;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      key: const ValueKey('welcome'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          Icons.waving_hand_outlined,
          color: colorScheme.primary,
          size: AppSizePrimitives.iconMd,
        ),
        const SizedBox(height: AppSpacingSemantics.gap.inline),
        Text(title, style: textTheme.headlineSmall),
        const SizedBox(height: AppSpacingSemantics.gap.inline),
        Text(message, style: textTheme.bodyMedium),
        const SizedBox(height: AppSpacingSemantics.gap.section),
        AppButton(
          label: primaryLabel,
          onPressed: onPrimary,
          isFullWidth: true,
        ),
      ],
    );
  }
}

class _LocationRationaleStep extends StatelessWidget {
  const _LocationRationaleStep({
    required this.title,
    required this.message,
    required this.primaryLabel,
    required this.secondaryLabel,
    required this.onPrimary,
    required this.onSecondary,
  });

  final String title;
  final String message;
  final String primaryLabel;
  final String secondaryLabel;
  final VoidCallback onPrimary;
  final VoidCallback onSecondary;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      key: const ValueKey('location'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          Icons.location_on_outlined,
          color: colorScheme.primary,
          size: AppSizePrimitives.iconMd,
        ),
        const SizedBox(height: AppSpacingSemantics.gap.inline),
        Text(title, style: textTheme.headlineSmall),
        const SizedBox(height: AppSpacingSemantics.gap.inline),
        Text(message, style: textTheme.bodyMedium),
        const SizedBox(height: AppSpacingSemantics.gap.section),
        AppButton(
          label: primaryLabel,
          onPressed: onPrimary,
          isFullWidth: true,
        ),
        const SizedBox(height: AppSpacingSemantics.gap.inline),
        AppButton(
          label: secondaryLabel,
          onPressed: onSecondary,
          variant: AppButtonVariant.secondary,
          isFullWidth: true,
        ),
      ],
    );
  }
}

class _OnboardingHeader extends StatelessWidget {
  const _OnboardingHeader({
    required this.step,
    required this.backLabel,
    required this.onBack,
  });

  final _OnboardingStep step;
  final String backLabel;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final showBack = step == _OnboardingStep.locationRationale;

    return Row(
      children: [
        if (showBack)
          TextButton.icon(
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back),
            label: Text(backLabel),
          )
        else
          const SizedBox(width: AppSpacingSemantics.gap.section),
        const Spacer(),
        _OnboardingProgressIndicator(step: step),
      ],
    );
  }
}

class _OnboardingProgressIndicator extends StatelessWidget {
  const _OnboardingProgressIndicator({required this.step});

  final _OnboardingStep step;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isWelcome = step == _OnboardingStep.welcome;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _ProgressDot(
          isActive: isWelcome,
          activeColor: colorScheme.primary,
          inactiveColor: colorScheme.outlineVariant,
        ),
        const SizedBox(width: AppSpacingSemantics.gap.compact),
        _ProgressDot(
          isActive: !isWelcome,
          activeColor: colorScheme.primary,
          inactiveColor: colorScheme.outlineVariant,
        ),
      ],
    );
  }
}

class _ProgressDot extends StatelessWidget {
  const _ProgressDot({
    required this.isActive,
    required this.activeColor,
    required this.inactiveColor,
  });

  final bool isActive;
  final Color activeColor;
  final Color inactiveColor;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      height: 8,
      width: isActive ? 24 : 8,
      decoration: BoxDecoration(
        color: isActive ? activeColor : inactiveColor,
        borderRadius: AppRadius.chip,
      ),
    );
  }
}
