import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../features/auth/application/providers/auth_domain_providers.dart';
import '../../../features/auth/domain/entities/manager_permission.dart';
import '../../../features/auth/domain/entities/profile_role.dart';
import '../../../features/auth/presentation/providers/auth_status_provider.dart';
import '../../../features/auth/presentation/providers/manager_permissions_controller.dart';
import '../screens/no_permission_screen.dart';

class ManagerPermissionRouteGuard extends ConsumerWidget {
  const ManagerPermissionRouteGuard({
    required this.permission,
    required this.child,
    super.key,
  });

  final ManagerPermission permission;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authStatus = ref.watch(authStatusProvider);
    final permissionsState = ref.watch(managerPermissionsControllerProvider);

    return authStatus.when(
      data: (status) {
        if (!status.isAvailable) {
          return const _PermissionLoadingState();
        }
        if (status.role == ProfileRole.admin) {
          return child;
        }
        if (status.role != ProfileRole.manager) {
          return _PermissionDeniedState(
            onRefresh: () => ref
                .read(managerPermissionsControllerProvider.notifier)
                .refreshManual(),
          );
        }
        if (permissionsState.isLoading) {
          return const _PermissionLoadingState();
        }
        final snapshot = permissionsState.snapshot;
        if (!snapshot.isConfigured || !snapshot.has(permission)) {
          developer.log(
            'Acesso de manager negado por permissões. permission=${permission.code}, configured=${snapshot.isConfigured}.',
            name: 'ManagerPermissionRouteGuard',
          );
          return _PermissionDeniedState(
            onRefresh: () => ref
                .read(managerPermissionsControllerProvider.notifier)
                .refreshManual(),
            onSignOut: () {
              ref.read(logoutUserProvider)();
            },
          );
        }
        return child;
      },
      loading: () => const _PermissionLoadingState(),
      error: (error, stackTrace) {
        developer.log(
          'Falha ao validar permissões de manager.',
          name: 'ManagerPermissionRouteGuard',
          error: error,
          stackTrace: stackTrace,
        );
        return _PermissionDeniedState(
          onRefresh: () => ref
              .read(managerPermissionsControllerProvider.notifier)
              .refreshManual(),
        );
      },
    );
  }
}

class _PermissionLoadingState extends StatelessWidget {
  const _PermissionLoadingState();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}

class _PermissionDeniedState extends StatelessWidget {
  const _PermissionDeniedState({
    required this.onRefresh,
    this.onSignOut,
  });

  final VoidCallback onRefresh;
  final VoidCallback? onSignOut;

  @override
  Widget build(BuildContext context) {
    return NoPermissionScreen(
      onRefreshPermissions: onRefresh,
      onSignOut: onSignOut,
    );
  }
}
