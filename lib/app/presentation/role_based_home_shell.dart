import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_transport/l10n/app_localizations.dart';

import '../../features/admin/presentation/screens/admin_home_shell.dart';
import '../../features/auth/domain/entities/auth_destination.dart';
import '../../features/auth/presentation/providers/auth_destination_provider.dart';
import '../../features/auth/presentation/providers/auth_status_provider.dart';
import '../../features/auth/presentation/screens/welcome_screen.dart';
import '../../features/client/presentation/screens/client_home_shell.dart';
import '../../features/driver/presentation/screens/driver_home_shell.dart';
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
        switch (destination) {
          case AuthDestination.client:
            return const ClientHomeShell();
          case AuthDestination.driver:
            return const DriverHomeShell();
          case AuthDestination.admin:
            return const AdminHomeShell();
          case AuthDestination.unauthenticated:
            return const WelcomeScreen();
        }
      },
      error: (error, stackTrace) {
        developer.log(
          'Falha ao resolver destino de autenticação.',
          name: 'RoleBasedHomeShell',
          error: error,
          stackTrace: stackTrace,
        );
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
