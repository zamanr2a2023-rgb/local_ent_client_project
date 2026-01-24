import 'package:flutter/material.dart';
import 'package:local_transport/l10n/app_localizations.dart';

import 'admin_module_screen.dart';

class AdminBalancesScreen extends StatelessWidget {
  const AdminBalancesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AdminModuleScreen(
      title: l10n.adminBalancesTitle,
      description: l10n.adminBalancesDescription,
    );
  }
}
