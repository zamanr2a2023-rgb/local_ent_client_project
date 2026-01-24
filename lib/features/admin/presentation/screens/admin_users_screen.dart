import 'package:flutter/material.dart';
import 'package:local_transport/l10n/app_localizations.dart';

import 'admin_module_screen.dart';

class AdminUsersScreen extends StatelessWidget {
  const AdminUsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AdminModuleScreen(
      title: l10n.adminUsersTitle,
      description: l10n.adminUsersDescription,
    );
  }
}
