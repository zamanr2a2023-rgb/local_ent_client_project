import 'package:flutter/material.dart';

import '../../../../app/presentation/widgets/settings_action_button.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import 'trip_package_management_screen.dart';
import 'trip_package_ops_queue_screen.dart';

class TripPackageWorkspaceScreen extends StatelessWidget {
  const TripPackageWorkspaceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: Text(l10n.tripPackageManagementTitle),
          actions: <Widget>[
            SettingsActionButton(tooltip: l10n.settingsAction),
          ],
          bottom: const TabBar(
            tabs: <Widget>[
              Tab(text: 'Operação'),
              Tab(text: 'Catálogo'),
            ],
          ),
        ),
        body: const TabBarView(
          children: <Widget>[
            TripPackageOpsQueueScreen(
              showScaffold: false,
              showSettingsAction: false,
            ),
            TripPackageManagementScreen(
              showScaffold: false,
              showSettingsAction: false,
            ),
          ],
        ),
      ),
    );
  }
}
