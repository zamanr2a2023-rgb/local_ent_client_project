import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_transport/l10n/app_localizations.dart';

import '../../../../app/presentation/navigation/app_routes.dart';
import '../../../../app/presentation/widgets/settings_action_button.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../auth/application/providers/auth_domain_providers.dart';
import '../../../auth/domain/entities/manager_permission.dart';
import '../../../auth/domain/entities/manager_permissions_snapshot.dart';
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
    final modules = _buildModules(l10n, permissionsState.snapshot);
    final hasAnyEnabledModule = modules.any((module) => module.isEnabled);
    final banner = _resolveBanner(
      l10n: l10n,
      state: permissionsState,
      hasAnyEnabledModule: hasAnyEnabledModule,
      onRefresh: permissionsController.refreshManual,
      onSignOut: () => ref.read(logoutUserProvider)(),
    );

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
                if (banner != null) ...[
                  banner,
                  const SizedBox(height: AppSpacing.s24),
                ],
                Text(l10n.managerHomeModulesTitle, style: AppTypography.title),
                const SizedBox(height: AppSpacing.s16),
                ...modules.map(
                  (module) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.s12),
                    child: _ManagerModuleCard(
                      item: module,
                      onTap: module.isEnabled
                          ? () {
                              developer.log(
                                'A abrir módulo ${module.title}. '
                                'permission=${module.requiredPermission.code}.',
                                name: 'ManagerHomeShell',
                              );
                              Navigator.of(context).pushNamed(module.routeName);
                            }
                          : () =>
                                _showLockedModuleDialog(context, l10n, module),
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

  List<_ManagerModuleItem> _buildModules(
    AppLocalizations l10n,
    ManagerPermissionsSnapshot snapshot,
  ) {
    return [
      _ManagerModuleItem(
        title: l10n.managerHomeModuleChatsTitle,
        description: l10n.managerHomeModuleChatsDescription,
        routeName: AppRoutes.opsChats,
        icon: Icons.chat_bubble_outline,
        requiredPermission: ManagerPermission.manageClientChats,
        isEnabled:
            snapshot.isConfigured &&
            snapshot.has(ManagerPermission.manageClientChats),
      ),
      _ManagerModuleItem(
        title: l10n.managerHomeModuleTripsTitle,
        description: l10n.managerHomeModuleTripsDescription,
        routeName: AppRoutes.managerTrips,
        icon: Icons.alt_route_outlined,
        requiredPermission: ManagerPermission.viewTrips,
        isEnabled:
            snapshot.isConfigured && snapshot.has(ManagerPermission.viewTrips),
      ),
      _ManagerModuleItem(
        title: l10n.managerHomeModuleSupportRequestsTitle,
        description: l10n.managerHomeModuleSupportRequestsDescription,
        routeName: AppRoutes.supportRequests,
        icon: Icons.support_agent_outlined,
        requiredPermission: ManagerPermission.viewSupportRequests,
        isEnabled:
            snapshot.isConfigured &&
            snapshot.has(ManagerPermission.viewSupportRequests),
      ),
      _ManagerModuleItem(
        title: l10n.managerHomeModuleDriversTitle,
        description: l10n.managerHomeModuleDriversDescription,
        routeName: AppRoutes.managerDrivers,
        icon: Icons.drive_eta_outlined,
        requiredPermission: ManagerPermission.viewDrivers,
        isEnabled:
            snapshot.isConfigured &&
            snapshot.has(ManagerPermission.viewDrivers),
      ),
      _ManagerModuleItem(
        title: l10n.operationalIncidentsTitle,
        description: l10n.operationalIncidentsDescription,
        routeName: AppRoutes.managerOperationalIncidents,
        icon: Icons.warning_amber_outlined,
        requiredPermission: ManagerPermission.viewTrips,
        isEnabled:
            snapshot.isConfigured &&
            snapshot.has(ManagerPermission.viewTrips) &&
            snapshot.has(ManagerPermission.viewDrivers),
      ),
      _ManagerModuleItem(
        title: l10n.operationalMonitoringSettingsTitle,
        description: l10n.operationalMonitoringSettingsDescription,
        routeName: AppRoutes.managerOperationalMonitoringSettings,
        icon: Icons.tune_outlined,
        requiredPermission: ManagerPermission.updateTripSupport,
        isEnabled:
            snapshot.isConfigured &&
            snapshot.has(ManagerPermission.updateTripSupport),
      ),
      _ManagerModuleItem(
        title: l10n.operationalReservationsTitle,
        description: l10n.operationalReservationsDescription,
        routeName: AppRoutes.opsReservations,
        icon: Icons.calendar_month_outlined,
        requiredPermission: ManagerPermission.viewTrips,
        isEnabled:
            snapshot.isConfigured &&
            snapshot.has(ManagerPermission.viewTrips) &&
            snapshot.has(ManagerPermission.viewDrivers) &&
            snapshot.has(ManagerPermission.viewClients),
      ),
      _ManagerModuleItem(
        title: l10n.managerHomeModuleReportsTitle,
        description: l10n.managerHomeModuleReportsDescription,
        routeName: AppRoutes.managerReports,
        icon: Icons.analytics_outlined,
        requiredPermission: ManagerPermission.viewReports,
        isEnabled:
            snapshot.isConfigured &&
            snapshot.has(ManagerPermission.viewReports),
      ),
      _ManagerModuleItem(
        title: l10n.adminTariffsTitle,
        description: l10n.adminTariffsDescription,
        routeName: AppRoutes.managerTariffs,
        icon: Icons.sell_outlined,
        requiredPermission: ManagerPermission.manageTariffs,
        isEnabled:
            snapshot.isConfigured &&
            snapshot.has(ManagerPermission.manageTariffs),
      ),
      _ManagerModuleItem(
        title: l10n.managerHomeModuleAuditTitle,
        description: l10n.managerHomeModuleAuditDescription,
        routeName: AppRoutes.managerAudit,
        icon: Icons.receipt_long_outlined,
        requiredPermission: ManagerPermission.viewAudit,
        isEnabled:
            snapshot.isConfigured && snapshot.has(ManagerPermission.viewAudit),
      ),
      _ManagerModuleItem(
        title: l10n.managerHomeModuleEventsTitle,
        description: l10n.managerHomeModuleEventsDescription,
        routeName: AppRoutes.managerEvents,
        icon: Icons.campaign_outlined,
        requiredPermission: ManagerPermission.manageEvents,
        isEnabled:
            snapshot.isConfigured &&
            snapshot.has(ManagerPermission.manageEvents),
      ),
      _ManagerModuleItem(
        title: l10n.managerHomeModuleTripPackagesTitle,
        description: l10n.managerHomeModuleTripPackagesDescription,
        routeName: AppRoutes.managerTripPackages,
        icon: Icons.luggage_outlined,
        requiredPermission: ManagerPermission.manageTripPackages,
        isEnabled:
            snapshot.isConfigured &&
            snapshot.has(ManagerPermission.manageTripPackages),
      ),
    ];
  }

  Widget? _resolveBanner({
    required AppLocalizations l10n,
    required ManagerPermissionsState state,
    required bool hasAnyEnabledModule,
    required VoidCallback onRefresh,
    required VoidCallback onSignOut,
  }) {
    if (!state.snapshot.isConfigured) {
      return _ManagerHomeStatusBanner(
        title: l10n.managerHomePermissionsPendingTitle,
        message: l10n.managerPermissionsUnconfiguredDescription,
        icon: Icons.admin_panel_settings_outlined,
        accentColor: AppColors.warning,
        primaryActionLabel: l10n.managerPermissionsRefreshAction,
        onPrimaryAction: onRefresh,
        isPrimaryLoading: state.isLoading,
        secondaryActionLabel: l10n.settingsSignOutAction,
        onSecondaryAction: onSignOut,
      );
    }
    if (hasAnyEnabledModule) {
      return null;
    }
    return _ManagerHomeStatusBanner(
      title: l10n.managerHomeNoModulesTitle,
      message: l10n.managerHomeNoModulesDescription,
      icon: Icons.lock_outline,
      accentColor: AppColors.brand,
      primaryActionLabel: l10n.managerPermissionsRefreshAction,
      onPrimaryAction: onRefresh,
      isPrimaryLoading: state.isLoading,
    );
  }

  Future<void> _showLockedModuleDialog(
    BuildContext context,
    AppLocalizations l10n,
    _ManagerModuleItem module,
  ) async {
    developer.log(
      'Tentativa de abrir módulo bloqueado ${module.title}. '
      'permission=${module.requiredPermission.code}.',
      name: 'ManagerHomeShell',
    );
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(l10n.managerHomeLockedModuleDialogTitle),
          content: Text(l10n.managerHomeLockedModuleDialogMessage),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(l10n.closeActionLabel),
            ),
          ],
        );
      },
    );
  }
}

class _ManagerModuleItem {
  const _ManagerModuleItem({
    required this.title,
    required this.description,
    required this.routeName,
    required this.icon,
    required this.requiredPermission,
    required this.isEnabled,
  });

  final String title;
  final String description;
  final String routeName;
  final IconData icon;
  final ManagerPermission requiredPermission;
  final bool isEnabled;
}

class _ManagerModuleCard extends StatelessWidget {
  const _ManagerModuleCard({required this.item, required this.onTap});

  final _ManagerModuleItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final titleColor = item.isEnabled
        ? AppColors.textPrimary
        : AppColors.textTertiary;
    final descriptionColor = item.isEnabled
        ? AppColors.textSecondary
        : AppColors.textTertiary;
    final iconColor = item.isEnabled ? AppColors.icon : AppColors.textTertiary;
    final iconBackgroundColor = item.isEnabled
        ? AppColors.background
        : AppColors.background.withValues(alpha: 0.72);
    final trailingIcon = item.isEnabled
        ? Icons.chevron_right
        : Icons.lock_outline;
    final trailingColor = item.isEnabled
        ? AppColors.icon
        : AppColors.warning.withValues(alpha: 0.88);

    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.s12),
        side: BorderSide(
          color: item.isEnabled
              ? AppColors.border
              : AppColors.border.withValues(alpha: 0.84),
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.s12),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.s8),
                decoration: BoxDecoration(
                  color: iconBackgroundColor,
                  borderRadius: BorderRadius.circular(AppSpacing.s8),
                ),
                child: Icon(item.icon, color: iconColor),
              ),
              const SizedBox(width: AppSpacing.s16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: AppTypography.title.copyWith(color: titleColor),
                    ),
                    const SizedBox(height: AppSpacing.s4),
                    Text(
                      item.description,
                      style: AppTypography.bodySmall.copyWith(
                        color: descriptionColor,
                      ),
                    ),
                    if (!item.isEnabled) ...[
                      const SizedBox(height: AppSpacing.s8),
                      Text(
                        AppLocalizations.of(
                          context,
                        ).managerHomeModuleLockedNote,
                        style: AppTypography.caption.copyWith(
                          color: AppColors.warning,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.s12),
              Icon(trailingIcon, color: trailingColor),
            ],
          ),
        ),
      ),
    );
  }
}

class _ManagerHomeStatusBanner extends StatelessWidget {
  const _ManagerHomeStatusBanner({
    required this.title,
    required this.message,
    required this.icon,
    required this.accentColor,
    required this.primaryActionLabel,
    required this.onPrimaryAction,
    required this.isPrimaryLoading,
    this.secondaryActionLabel,
    this.onSecondaryAction,
  });

  final String title;
  final String message;
  final IconData icon;
  final Color accentColor;
  final String primaryActionLabel;
  final VoidCallback onPrimaryAction;
  final bool isPrimaryLoading;
  final String? secondaryActionLabel;
  final VoidCallback? onSecondaryAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.s12),
        border: Border.all(color: accentColor.withValues(alpha: 0.36)),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: AppSpacing.s12,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.all(AppSpacing.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.s8),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppSpacing.s8),
                ),
                child: Icon(icon, color: accentColor),
              ),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppTypography.title),
                    const SizedBox(height: AppSpacing.s4),
                    Text(message, style: AppTypography.bodySmall),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s16),
          FilledButton(
            onPressed: isPrimaryLoading ? null : onPrimaryAction,
            child: isPrimaryLoading
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(primaryActionLabel),
          ),
          if (secondaryActionLabel != null && onSecondaryAction != null) ...[
            const SizedBox(height: AppSpacing.s12),
            OutlinedButton(
              onPressed: onSecondaryAction,
              child: Text(secondaryActionLabel!),
            ),
          ],
        ],
      ),
    );
  }
}
