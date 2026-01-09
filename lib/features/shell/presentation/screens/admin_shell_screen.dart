import 'package:flutter/material.dart';

import '../../../../app/l10n/app_localizations_ext.dart';
import '../../../../app/theme/semantic/app_spacing_semantics.dart';
import '../../../admin/presentation/screens/admin_audit_screen.dart';
import '../../../admin/presentation/screens/admin_dashboard_screen.dart';
import '../../../admin/presentation/screens/admin_fleet_screen.dart';
import '../../../admin/presentation/screens/admin_reports_screen.dart';
import '../../../admin/presentation/screens/admin_tariffs_screen.dart';
import '../../../admin/presentation/screens/admin_users_screen.dart';

class AdminShellScreen extends StatefulWidget {
  const AdminShellScreen({super.key});

  @override
  State<AdminShellScreen> createState() => _AdminShellScreenState();
}

class _AdminShellScreenState extends State<AdminShellScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isWide = MediaQuery.of(context).size.width >= 900;
    final screens = const [
      AdminDashboardScreen(),
      AdminUsersScreen(),
      AdminFleetScreen(),
      AdminTariffsScreen(),
      AdminReportsScreen(),
      AdminAuditScreen(),
    ];

    if (isWide) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: _selectedIndex,
              onDestinationSelected: (index) {
                setState(() {
                  _selectedIndex = index;
                });
              },
              labelType: NavigationRailLabelType.all,
              destinations: [
                NavigationRailDestination(
                  icon: const Icon(Icons.dashboard_outlined),
                  label: Text(l10n.adminTabDashboard),
                ),
                NavigationRailDestination(
                  icon: const Icon(Icons.people_outline),
                  label: Text(l10n.adminTabUsers),
                ),
                NavigationRailDestination(
                  icon: const Icon(Icons.local_shipping_outlined),
                  label: Text(l10n.adminTabFleet),
                ),
                NavigationRailDestination(
                  icon: const Icon(Icons.attach_money_outlined),
                  label: Text(l10n.adminTabTariffs),
                ),
                NavigationRailDestination(
                  icon: const Icon(Icons.bar_chart_outlined),
                  label: Text(l10n.adminTabReports),
                ),
                NavigationRailDestination(
                  icon: const Icon(Icons.fact_check_outlined),
                  label: Text(l10n.adminTabAudit),
                ),
              ],
            ),
            const VerticalDivider(width: 1),
            Expanded(
              child: IndexedStack(
                index: _selectedIndex,
                children: screens,
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: screens,
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.only(top: AppSpacingSemantics.gap.compact),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: (index) {
            setState(() {
              _selectedIndex = index;
            });
          },
          type: BottomNavigationBarType.fixed,
          items: [
            BottomNavigationBarItem(
              icon: const Icon(Icons.dashboard_outlined),
              label: l10n.adminTabDashboard,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.people_outline),
              label: l10n.adminTabUsers,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.local_shipping_outlined),
              label: l10n.adminTabFleet,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.attach_money_outlined),
              label: l10n.adminTabTariffs,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.bar_chart_outlined),
              label: l10n.adminTabReports,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.fact_check_outlined),
              label: l10n.adminTabAudit,
            ),
          ],
        ),
      ),
    );
  }
}
