import 'dart:developer' as developer;
import '../../../../app/presentation/navigation/app_routes.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_transport/l10n/app_localizations.dart';

import '../../../../app/presentation/widgets/settings_action_button.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../providers/admin_status_provider.dart';

class AdminHomeShell extends ConsumerWidget {
  const AdminHomeShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final status = ref.watch(adminStatusProvider);
    final modules = <_AdminModuleItem>[
      _AdminModuleItem(
        title: l10n.adminUsersTitle,
        description: l10n.adminUsersDescription,
        routeName: AppRoutes.adminUsers,
        icon: Icons.people_outline,
      ),
      _AdminModuleItem(
        title: l10n.adminManagerPermissionsTitle,
        description: l10n.adminManagerPermissionsDescription,
        routeName: AppRoutes.adminManagerPermissions,
        icon: Icons.admin_panel_settings_outlined,
      ),
      _AdminModuleItem(
        title: l10n.adminSupportRequestsTitle,
        description: l10n.adminSupportRequestsDescription,
        routeName: AppRoutes.supportRequests,
        icon: Icons.support_agent_outlined,
      ),
      _AdminModuleItem(
        title: l10n.adminHomeSupportConversationsTitle,
        description: l10n.adminHomeSupportConversationsDescription,
        routeName: AppRoutes.opsChats,
        icon: Icons.chat_bubble_outline,
      ),
      _AdminModuleItem(
        title: l10n.operationalIncidentsTitle,
        description: l10n.operationalIncidentsDescription,
        routeName: AppRoutes.adminOperationalIncidents,
        icon: Icons.warning_amber_outlined,
      ),
      _AdminModuleItem(
        title: l10n.operationalMonitoringSettingsTitle,
        description: l10n.operationalMonitoringSettingsDescription,
        routeName: AppRoutes.adminOperationalMonitoringSettings,
        icon: Icons.tune_outlined,
      ),
      _AdminModuleItem(
        title: l10n.operationalReservationsTitle,
        description: l10n.operationalReservationsDescription,
        routeName: AppRoutes.opsReservations,
        icon: Icons.calendar_month_outlined,
      ),
      _AdminModuleItem(
        title: l10n.adminSupportSettingsTitle,
        description: l10n.adminSupportSettingsDescription,
        routeName: AppRoutes.adminSupportSettings,
        icon: Icons.phone_in_talk_outlined,
      ),
      _AdminModuleItem(
        title: l10n.adminEventsTitle,
        description: l10n.adminEventsDescription,
        routeName: AppRoutes.adminEvents,
        icon: Icons.campaign_outlined,
      ),
      _AdminModuleItem(
        title: l10n.adminFleetTitle,
        description: l10n.adminFleetDescription,
        routeName: AppRoutes.adminFleet,
        icon: Icons.local_shipping_outlined,
      ),
      _AdminModuleItem(
        title: l10n.adminTransportTypesTitle,
        description: l10n.adminTransportTypesDescription,
        routeName: AppRoutes.adminTransportTypes,
        icon: Icons.category_outlined,
      ),
      _AdminModuleItem(
        title: l10n.tripPackageManagementTitle,
        description: l10n.tripPackageManagementDescription,
        routeName: AppRoutes.adminTripPackages,
        icon: Icons.luggage_outlined,
      ),
      _AdminModuleItem(
        title: l10n.adminTariffsTitle,
        description: l10n.adminTariffsDescription,
        routeName: AppRoutes.adminTariffs,
        icon: Icons.payments_outlined,
      ),
      _AdminModuleItem(
        title: l10n.adminBalancesTitle,
        description: l10n.adminBalancesDescription,
        routeName: AppRoutes.adminBalances,
        icon: Icons.account_balance_wallet_outlined,
      ),
      _AdminModuleItem(
        title: l10n.adminCurrencySettingsTitle,
        description: l10n.adminCurrencySettingsDescription,
        routeName: AppRoutes.adminCurrencySettings,
        icon: Icons.currency_exchange,
      ),
      _AdminModuleItem(
        title: l10n.adminReportsTitle,
        description: l10n.adminReportsDescription,
        routeName: AppRoutes.adminReports,
        icon: Icons.analytics_outlined,
      ),
      _AdminModuleItem(
        title: l10n.adminAuditTitle,
        description: l10n.adminAuditDescription,
        routeName: AppRoutes.adminAudit,
        icon: Icons.receipt_long_outlined,
      ),
    ];
    final warningBanner = status.maybeWhen(
      data: (adminStatus) {
        if (adminStatus.missingConfigs.isEmpty) {
          return null;
        }
        return _AdminMissingConfigBanner(
          missingConfigs: adminStatus.missingConfigs,
        );
      },
      orElse: () => null,
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l10n.adminHomeTitle),
        actions: [SettingsActionButton(tooltip: l10n.settingsAction)],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s24),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.adminHomeHeadline, style: AppTypography.headline),
                const SizedBox(height: AppSpacing.s8),
                Text(l10n.adminHomeBody, style: AppTypography.body),
                const SizedBox(height: AppSpacing.s24),
                if (warningBanner != null) ...[
                  warningBanner,
                  const SizedBox(height: AppSpacing.s24),
                ],
                Text(l10n.adminHomeModulesTitle, style: AppTypography.title),
                const SizedBox(height: AppSpacing.s16),
                ...modules.map(
                  (module) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.s12),
                    child: _AdminModuleCard(
                      item: module,
                      onTap: () {
                        developer.log(
                          'A abrir módulo ${module.title}.',
                          name: 'AdminHomeShell',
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
}

class _AdminModuleItem {
  const _AdminModuleItem({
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

class _AdminModuleCard extends StatelessWidget {
  const _AdminModuleCard({required this.item, required this.onTap});

  final _AdminModuleItem item;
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(AppSpacing.s8),
                ),
                padding: const EdgeInsets.all(AppSpacing.s8),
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

class _AdminMissingConfigBanner extends StatelessWidget {
  const _AdminMissingConfigBanner({required this.missingConfigs});

  final List<String> missingConfigs;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final missingLabels = missingConfigs
        .map((config) => _missingConfigLabel(l10n, config))
        .toList();
    final ctaRoute = _missingConfigRoute(missingConfigs);
    final ctaLabel = _missingConfigCtaLabel(l10n, ctaRoute);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.s12),
        border: Border.all(color: AppColors.warning.withValues(alpha: 0.4)),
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
                  color: AppColors.warning.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(AppSpacing.s8),
                ),
                child: const Icon(
                  Icons.warning_amber_rounded,
                  color: AppColors.warning,
                ),
              ),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.adminStatusMissingConfigTitle,
                      style: AppTypography.title,
                    ),
                    const SizedBox(height: AppSpacing.s4),
                    Text(
                      l10n.adminStatusMissingConfigBody,
                      style: AppTypography.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s12),
          ...missingLabels.map(
            (label) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.s8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('• ', style: AppTypography.bodySmall),
                  Expanded(child: Text(label, style: AppTypography.bodySmall)),
                ],
              ),
            ),
          ),
          if (ctaRoute != null && ctaLabel != null) ...[
            const SizedBox(height: AppSpacing.s4),
            TextButton(
              onPressed: () => Navigator.of(context).pushNamed(ctaRoute),
              style: TextButton.styleFrom(foregroundColor: AppColors.brand),
              child: Text(ctaLabel),
            ),
          ],
        ],
      ),
    );
  }

  String _missingConfigLabel(AppLocalizations l10n, String config) {
    switch (config) {
      case 'config/cancellation_policy_admin':
        return l10n.adminStatusMissingConfigCancellationPolicy;
      case 'tariffs/admin_default':
      case 'tariffs/public_default':
        return l10n.adminStatusMissingConfigDefaultTariff;
      case 'config/currency':
        return l10n.adminStatusMissingConfigCurrency;
      case 'config/support':
        return l10n.adminStatusMissingConfigSupportPhone;
      case 'config/operations_monitoring':
        return l10n.adminStatusMissingConfigOperationalMonitoring;
      default:
        return l10n.adminStatusMissingConfigUnknown;
    }
  }

  String? _missingConfigRoute(List<String> configs) {
    if (configs.contains('config/operations_monitoring')) {
      return AppRoutes.adminOperationalMonitoringSettings;
    }
    if (configs.contains('config/support')) {
      return AppRoutes.adminSupportSettings;
    }
    if (configs.contains('config/currency')) {
      return AppRoutes.adminCurrencySettings;
    }
    if (configs.contains('tariffs/admin_default') ||
        configs.contains('tariffs/public_default') ||
        configs.contains('config/cancellation_policy_admin')) {
      return AppRoutes.adminTariffs;
    }
    return null;
  }

  String? _missingConfigCtaLabel(AppLocalizations l10n, String? route) {
    if (route == AppRoutes.adminTariffs) {
      return l10n.adminStatusMissingConfigCtaTariffs;
    }
    if (route == AppRoutes.adminCurrencySettings) {
      return l10n.adminStatusMissingConfigCtaCurrency;
    }
    if (route == AppRoutes.adminSupportSettings) {
      return l10n.adminStatusMissingConfigCtaSupportPhone;
    }
    if (route == AppRoutes.adminOperationalMonitoringSettings) {
      return l10n.adminStatusMissingConfigCtaOperationalMonitoring;
    }
    return null;
  }
}
