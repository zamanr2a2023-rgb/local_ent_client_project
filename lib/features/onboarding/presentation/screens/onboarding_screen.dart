import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../app/l10n/app_localizations_ext.dart';
import '../../../../app/router/app_role.dart';
import '../../../../app/router/routes.dart';
import '../../../../app/theme/spacing.dart';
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
    target: LatLng(38.7223, -9.1393),
    zoom: 13,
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
            child: ColoredBox(
              color: theme.colorScheme.surface.withValues(alpha: 0.12),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Align(
                alignment: Alignment.bottomCenter,
                child: AppCard(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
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
                            primaryLabel: l10n.onboardingLocationAllowAction,
                            secondaryLabel: l10n.onboardingLocationSkipAction,
                            onPrimary: () => _completeOnboarding(
                              allowLocation: true,
                            ),
                            onSecondary: () => _completeOnboarding(
                              allowLocation: false,
                            ),
                          ),
                  ),
                ),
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
      AppRole.client => AppRoutes.clientHome,
      AppRole.driver => AppRoutes.driverHome,
      AppRole.admin => AppRoutes.clientHome,
      AppRole.superAdmin => AppRoutes.clientHome,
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

    return Column(
      key: const ValueKey('welcome'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: textTheme.headlineSmall),
        const SizedBox(height: AppSpacing.sm),
        Text(message, style: textTheme.bodyMedium),
        const SizedBox(height: AppSpacing.lg),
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

    return Column(
      key: const ValueKey('location'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: textTheme.headlineSmall),
        const SizedBox(height: AppSpacing.sm),
        Text(message, style: textTheme.bodyMedium),
        const SizedBox(height: AppSpacing.lg),
        AppButton(
          label: primaryLabel,
          onPressed: onPrimary,
          isFullWidth: true,
        ),
        const SizedBox(height: AppSpacing.sm),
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
