import 'dart:developer' as developer;
import '../../../../app/presentation/navigation/app_routes.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_transport/l10n/app_localizations.dart';

import '../../../../app/presentation/widgets/settings_action_button.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../auth/application/providers/auth_domain_providers.dart';
import '../../../auth/domain/entities/manager_permission.dart';
import '../../../auth/presentation/providers/manager_permissions_controller.dart';

class ManagerHomeShell extends ConsumerWidget {
  const ManagerHomeShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final permissionsState = ref.watch(managerPermissionsControllerProvider);
    final permissionsController = ref.read(
      managerPermissionsControllerProvider.notifier,
    );

    if (!permissionsState.snapshot.isConfigured) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: Text(l10n.managerHomeTitle),
          actions: [SettingsActionButton(tooltip: l10n.settingsAction)],
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.s24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    l10n.managerNoPermissionTitle,
                    style: AppTypography.headline,
                  ),
                  const SizedBox(height: AppSpacing.s8),
                  Text(
                    l10n.managerPermissionsUnconfiguredDescription,
                    style: AppTypography.body,
                  ),
                  const SizedBox(height: AppSpacing.s16),
                  FilledButton(
                    onPressed: permissionsState.isLoading
                        ? null
                        : permissionsController.refreshManual,
                    child: permissionsState.isLoading
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(l10n.managerPermissionsRefreshAction),
                  ),
                  const SizedBox(height: AppSpacing.s12),
                  OutlinedButton(
                    onPressed: () => ref.read(logoutUserProvider)(),
                    child: Text(l10n.settingsSignOutAction),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final modules = <_ManagerModuleItem>[
      if (_hasPermission(permissionsState, ManagerPermission.viewTrips))
        _ManagerModuleItem(
          title: l10n.managerHomeModuleTripsTitle,
          description: l10n.managerHomeModuleTripsDescription,
          routeName: AppRoutes.managerTrips,
          icon: Icons.alt_route_outlined,
        ),
      if (_hasPermission(
        permissionsState,
        ManagerPermission.viewSupportRequests,
      ))
        _ManagerModuleItem(
          title: l10n.managerHomeModuleSupportRequestsTitle,
          description: l10n.managerHomeModuleSupportRequestsDescription,
          routeName: AppRoutes.supportRequests,
          icon: Icons.support_agent_outlined,
        ),
      if (_hasPermission(permissionsState, ManagerPermission.viewDrivers))
        _ManagerModuleItem(
          title: l10n.managerHomeModuleDriversTitle,
          description: l10n.managerHomeModuleDriversDescription,
          routeName: AppRoutes.managerDrivers,
          icon: Icons.drive_eta_outlined,
        ),
      if (_hasPermission(permissionsState, ManagerPermission.viewReports))
        _ManagerModuleItem(
          title: l10n.managerHomeModuleReportsTitle,
          description: l10n.managerHomeModuleReportsDescription,
          routeName: AppRoutes.managerReports,
          icon: Icons.analytics_outlined,
        ),
      if (_hasPermission(permissionsState, ManagerPermission.viewAudit))
        _ManagerModuleItem(
          title: l10n.managerHomeModuleAuditTitle,
          description: l10n.managerHomeModuleAuditDescription,
          routeName: AppRoutes.managerAudit,
          icon: Icons.receipt_long_outlined,
        ),
      if (_hasPermission(permissionsState, ManagerPermission.manageEvents))
        _ManagerModuleItem(
          title: l10n.managerHomeModuleEventsTitle,
          description: l10n.managerHomeModuleEventsDescription,
          routeName: AppRoutes.managerEvents,
          icon: Icons.campaign_outlined,
        ),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l10n.managerHomeTitle),
        actions: [SettingsActionButton(tooltip: l10n.settingsAction)],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.s24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.managerHomeHeadline, style: AppTypography.headline),
                const SizedBox(height: AppSpacing.s8),
                Text(
                  l10n.managerHomeDescription,
                  style: AppTypography.body,
                ),
                const SizedBox(height: AppSpacing.s24),
                Text(l10n.managerHomeModulesTitle, style: AppTypography.title),
                const SizedBox(height: AppSpacing.s16),
                if (modules.isEmpty)
                  Text(
                    l10n.managerNoPermissionDescription,
                    style: AppTypography.body,
                  ),
                ...modules.map(
                  (module) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.s12),
                    child: _ManagerModuleCard(
                      item: module,
                      onTap: () {
                        developer.log(
                          'A abrir módulo ${module.title}.',
                          name: 'ManagerHomeShell',
                        );
                        Navigator.of(context).pushNamed(module.routeName);
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  bool _hasPermission(
    ManagerPermissionsState state,
    ManagerPermission permission,
  ) {
    return state.snapshot.has(permission);
  }
}

class _ManagerModuleItem {
  const _ManagerModuleItem({
    required this.title,
    required this.description,
    required this.routeName,
    required this.icon,
  });

  final String title;
  final String description;
  final String routeName;
  final IconData icon;
}

class _ManagerModuleCard extends StatelessWidget {
  const _ManagerModuleCard({required this.item, required this.onTap});

  final _ManagerModuleItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.s12),
        side: const BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.s12),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.s8),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(AppSpacing.s8),
                ),
                child: Icon(item.icon, color: AppColors.icon),
              ),
              const SizedBox(width: AppSpacing.s16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.title, style: AppTypography.title),
                    const SizedBox(height: AppSpacing.s4),
                    Text(item.description, style: AppTypography.bodySmall),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.icon),
            ],
          ),
        ),
      ),
    );
  }
}
