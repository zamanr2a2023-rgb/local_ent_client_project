import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_transport/l10n/app_localizations.dart';

import '../../features/auth/domain/entities/auth_destination.dart';
import '../../features/auth/domain/exceptions/user_profile_exceptions.dart';
import '../../features/auth/domain/providers/auth_domain_providers.dart';
import '../../features/auth/presentation/providers/auth_destination_provider.dart';
import '../../features/auth/presentation/providers/auth_status_provider.dart';
import '../../features/auth/presentation/screens/profile_missing_screen.dart';
import '../../features/onboarding/presentation/screens/onboarding_gate.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../ui/components/app_button.dart';

class RoleBasedHomeShell extends ConsumerWidget {
  const RoleBasedHomeShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final destinationState = ref.watch(authDestinationProvider);

    return destinationState.when(
      data: (destination) {
        developer.log(
          'Destino resolvido: ${destination.name}.',
          name: 'RoleBasedHomeShell',
        );
        return _RoleRedirector(destination: destination);
      },
      error: (error, stackTrace) {
        developer.log(
          'Falha ao resolver destino de autenticação.',
          name: 'RoleBasedHomeShell',
          error: error,
          stackTrace: stackTrace,
        );
        if (error is UserProfileMissingException ||
            error is UserProfileRoleUnsupportedException) {
          return ProfileMissingScreen(
            onRetry: () {
              ref.invalidate(authStatusProvider);
              ref.invalidate(authDestinationProvider);
            },
            onSignOut: () => _signOutAndReset(context, ref),
          );
        }
        return _AuthErrorState(
          onRetry: () {
            ref.invalidate(authStatusProvider);
            ref.invalidate(authDestinationProvider);
          },
        );
      },
      loading: () => const _AuthLoadingState(),
    );
  }

  Future<void> _signOutAndReset(BuildContext context, WidgetRef ref) async {
    developer.log(
      'A terminar sessão após falha de perfil.',
      name: 'RoleBasedHomeShell',
    );
    try {
      await ref.read(signOutProvider)();
      ref.invalidate(authStatusProvider);
      ref.invalidate(authDestinationProvider);
      if (context.mounted) {
        Navigator.of(context).pushNamedAndRemoveUntil(
          '/welcome',
          (route) => false,
        );
      }
    } catch (error, stackTrace) {
      developer.log(
        'Falha ao terminar sessão.',
        name: 'RoleBasedHomeShell',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }
}

class _AuthLoadingState extends StatelessWidget {
  const _AuthLoadingState();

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
                  l10n.authLoadingMessage,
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

class _RoleRedirector extends StatelessWidget {
  const _RoleRedirector({required this.destination});

  final AuthDestination destination;

  @override
  Widget build(BuildContext context) {
    if (destination == AuthDestination.unauthenticated) {
      return const OnboardingGate(nextRouteName: '/welcome');
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final routeName = _routeFor(destination);
      developer.log(
        'A redirecionar para $routeName.',
        name: 'RoleBasedHomeShell',
      );
      Navigator.of(context).pushNamedAndRemoveUntil(
        routeName,
        (route) => false,
      );
    });
    return const _AuthLoadingState();
  }

  String _routeFor(AuthDestination destination) {
    switch (destination) {
      case AuthDestination.client:
        return '/client/dashboard';
      case AuthDestination.driver:
        return '/driver/home';
      case AuthDestination.admin:
        return '/admin/home';
      case AuthDestination.unauthenticated:
        return '/welcome';
    }
  }
}

class _AuthErrorState extends StatelessWidget {
  const _AuthErrorState({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s24),
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.authErrorTitle,
                  style: AppTypography.headline,
                ),
                const SizedBox(height: AppSpacing.s8),
                Text(
                  l10n.authErrorDescription,
                  style: AppTypography.body,
                ),
                const SizedBox(height: AppSpacing.s24),
                AppPrimaryButton(
                  label: l10n.authErrorRetry,
                  onPressed: onRetry,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
