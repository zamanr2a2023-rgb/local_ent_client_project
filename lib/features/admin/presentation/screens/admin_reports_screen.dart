import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/presentation/widgets/settings_action_button.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/domain/entities/profile_role.dart';
import '../../../auth/presentation/providers/auth_status_provider.dart';
import '../../../reports/domain/entities/reports_tab.dart';
import '../widgets/reports/admin_client_statement_tab.dart';
import '../widgets/reports/admin_driver_statement_tab.dart';
import '../widgets/reports/admin_operational_panorama_tab.dart';

class AdminReportsScreen extends ConsumerStatefulWidget {
  const AdminReportsScreen({super.key});

  @override
  ConsumerState<AdminReportsScreen> createState() => _AdminReportsScreenState();
}

class _AdminReportsScreenState extends ConsumerState<AdminReportsScreen> {
  ReportsTab _selectedTab = ReportsTab.operationalPanorama;
  final Set<ReportsTab> _loadedTabs = <ReportsTab>{
    ReportsTab.operationalPanorama,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final authStatus = ref.watch(authStatusProvider).valueOrNull;
    final canViewClientStatement = authStatus?.role != ProfileRole.manager;
    final availableTabs = <ReportsTab>[
      ReportsTab.operationalPanorama,
      if (canViewClientStatement) ReportsTab.clientStatement,
      ReportsTab.driverStatement,
    ];
    final selectedTab = availableTabs.contains(_selectedTab)
        ? _selectedTab
        : ReportsTab.operationalPanorama;
    final selectedIndex = availableTabs.indexOf(selectedTab);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l10n.adminReportsTitle),
        actions: [SettingsActionButton(tooltip: l10n.settingsAction)],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.s16,
                AppSpacing.s12,
                AppSpacing.s16,
                AppSpacing.s8,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.adminReportsHeadline,
                    style: AppTypography.title,
                  ),
                  const SizedBox(height: AppSpacing.s4),
                  Text(
                    l10n.adminReportsDescription,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodySmall,
                  ),
                  const SizedBox(height: AppSpacing.s12),
                  _ReportsTabsBar(
                    selectedTab: selectedTab,
                    tabs: availableTabs,
                    onTabSelected: (tab) {
                      setState(() {
                        _selectedTab = tab;
                        _loadedTabs.add(tab);
                      });
                    },
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: IndexedStack(
                index: selectedIndex,
                children: availableTabs
                    .map((tab) {
                      if (!_loadedTabs.contains(tab)) {
                        return const SizedBox.shrink();
                      }
                      switch (tab) {
                        case ReportsTab.operationalPanorama:
                          return const AdminOperationalPanoramaTab();
                        case ReportsTab.clientStatement:
                          return const AdminClientStatementTab();
                        case ReportsTab.driverStatement:
                          return const AdminDriverStatementTab();
                      }
                    })
                    .toList(growable: false),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReportsTabsBar extends StatelessWidget {
  const _ReportsTabsBar({
    required this.selectedTab,
    required this.tabs,
    required this.onTabSelected,
  });

  final ReportsTab selectedTab;
  final List<ReportsTab> tabs;
  final ValueChanged<ReportsTab> onTabSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: SegmentedButton<ReportsTab>(
        showSelectedIcon: false,
        segments: tabs
            .map(
              (tab) => ButtonSegment<ReportsTab>(
                value: tab,
                label: Text(_label(context, tab)),
              ),
            )
            .toList(growable: false),
        selected: {selectedTab},
        onSelectionChanged: (selection) => onTabSelected(selection.first),
      ),
    );
  }

  String _label(BuildContext context, ReportsTab tab) {
    final l10n = AppLocalizations.of(context);
    switch (tab) {
      case ReportsTab.operationalPanorama:
        return l10n.adminOpsPanoramaTitle;
      case ReportsTab.clientStatement:
        return l10n.adminClientStatementTitle;
      case ReportsTab.driverStatement:
        return l10n.adminDriverStatementTitle;
    }
  }
}
