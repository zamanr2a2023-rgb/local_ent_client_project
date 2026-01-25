import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:local_transport/l10n/app_localizations.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../app/presentation/widgets/settings_action_button.dart';

class AdminHomeShell extends StatelessWidget {
  const AdminHomeShell({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final modules = <_AdminModuleItem>[
      _AdminModuleItem(
        title: l10n.adminUsersTitle,
        description: l10n.adminUsersDescription,
        routeName: '/admin/users',
        icon: Icons.people_outline,
      ),
      _AdminModuleItem(
        title: l10n.adminEventsTitle,
        description: l10n.adminEventsDescription,
        routeName: '/admin/events',
        icon: Icons.campaign_outlined,
      ),
      _AdminModuleItem(
        title: l10n.adminFleetTitle,
        description: l10n.adminFleetDescription,
        routeName: '/admin/fleet',
        icon: Icons.local_shipping_outlined,
      ),
      _AdminModuleItem(
        title: l10n.adminTariffsTitle,
        description: l10n.adminTariffsDescription,
        routeName: '/admin/tariffs',
        icon: Icons.payments_outlined,
      ),
      _AdminModuleItem(
        title: l10n.adminBalancesTitle,
        description: l10n.adminBalancesDescription,
        routeName: '/admin/balances',
        icon: Icons.account_balance_wallet_outlined,
      ),
      _AdminModuleItem(
        title: l10n.adminReportsTitle,
        description: l10n.adminReportsDescription,
        routeName: '/admin/reports',
        icon: Icons.analytics_outlined,
      ),
      _AdminModuleItem(
        title: l10n.adminAuditTitle,
        description: l10n.adminAuditDescription,
        routeName: '/admin/audit',
        icon: Icons.receipt_long_outlined,
      ),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l10n.adminHomeTitle),
        actions: [
          SettingsActionButton(tooltip: l10n.settingsAction),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s24),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.adminHomeHeadline,
                  style: AppTypography.headline,
                ),
                const SizedBox(height: AppSpacing.s8),
                Text(
                  l10n.adminHomeBody,
                  style: AppTypography.body,
                ),
                const SizedBox(height: AppSpacing.s24),
                Text(
                  l10n.adminHomeModulesTitle,
                  style: AppTypography.title,
                ),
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
  const _AdminModuleCard({
    required this.item,
    required this.onTap,
  });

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
                child: Icon(
                  item.icon,
                  color: AppColors.icon,
                ),
              ),
              const SizedBox(width: AppSpacing.s16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: AppTypography.title,
                    ),
                    const SizedBox(height: AppSpacing.s4),
                    Text(
                      item.description,
                      style: AppTypography.bodySmall,
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right,
                color: AppColors.icon,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
