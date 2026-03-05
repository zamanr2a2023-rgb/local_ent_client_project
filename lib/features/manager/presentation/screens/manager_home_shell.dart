import 'dart:developer' as developer;
import '../../../../app/presentation/navigation/app_routes.dart';

import 'package:flutter/material.dart';

import '../../../../app/presentation/widgets/settings_action_button.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';

class ManagerHomeShell extends StatelessWidget {
  const ManagerHomeShell({super.key});

  @override
  Widget build(BuildContext context) {
    final modules = <_ManagerModuleItem>[
      const _ManagerModuleItem(
        title: 'Viagens Operacionais',
        description: 'Acompanhe viagens e execute ações de suporte.',
        routeName: AppRoutes.managerTrips,
        icon: Icons.alt_route_outlined,
      ),
      const _ManagerModuleItem(
        title: 'Pedidos de password',
        description: 'Resolva pedidos operacionais de recuperação de acesso.',
        routeName: AppRoutes.supportRequests,
        icon: Icons.support_agent_outlined,
      ),
      const _ManagerModuleItem(
        title: 'Motoristas',
        description: 'Gerir estado operacional e atribuições de viaturas.',
        routeName: AppRoutes.managerDrivers,
        icon: Icons.drive_eta_outlined,
      ),
      const _ManagerModuleItem(
        title: 'Relatórios',
        description: 'Consultar indicadores operacionais com filtros.',
        routeName: AppRoutes.managerReports,
        icon: Icons.analytics_outlined,
      ),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Operações'),
        actions: const [SettingsActionButton(tooltip: 'Definições')],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Centro Operacional', style: AppTypography.headline),
              const SizedBox(height: AppSpacing.s8),
              const Text(
                'Acesso rápido a suporte de viagens e gestão operacional de motoristas.',
                style: AppTypography.body,
              ),
              const SizedBox(height: AppSpacing.s24),
              const Text('Módulos', style: AppTypography.title),
              const SizedBox(height: AppSpacing.s16),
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
    );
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
