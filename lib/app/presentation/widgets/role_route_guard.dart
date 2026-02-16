import 'dart:developer' as developer;
import '../navigation/app_routes.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../features/auth/domain/entities/profile_role.dart';
import '../../../features/auth/presentation/providers/auth_status_provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';

class RoleRouteGuard extends ConsumerWidget {
  const RoleRouteGuard({
    required this.allowedRoles,
    required this.child,
    super.key,
  });

  final Set<ProfileRole> allowedRoles;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authStatusState = ref.watch(authStatusProvider);
    return authStatusState.when(
      data: (status) {
        if (!status.isAvailable || !allowedRoles.contains(status.role)) {
          developer.log(
            'Acesso negado para o papel ${status.role.name}.',
            name: 'RoleRouteGuard',
          );
          _redirectToRoleRouter(context);
          return const _GuardLoadingState();
        }
        return child;
      },
      loading: () => const _GuardLoadingState(),
      error: (error, stackTrace) {
        developer.log(
          'Falha ao validar acesso por papel.',
          name: 'RoleRouteGuard',
          error: error,
          stackTrace: stackTrace,
        );
        _redirectToRoleRouter(context);
        return const _GuardLoadingState();
      },
    );
  }

  void _redirectToRoleRouter(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!context.mounted) {
        return;
      }
      Navigator.of(
        context,
      ).pushNamedAndRemoveUntil(AppRoutes.roleRouter, (route) => false);
    });
  }
}

class _GuardLoadingState extends StatelessWidget {
  const _GuardLoadingState();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: const SafeArea(
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(AppSpacing.s24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: AppSpacing.s16),
                Text(
                  'A validar permissões...',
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
