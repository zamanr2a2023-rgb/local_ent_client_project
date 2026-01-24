import 'package:flutter/material.dart';
import 'package:local_transport/l10n/app_localizations.dart';

import 'admin_module_screen.dart';

class AdminReportsScreen extends StatelessWidget {
  const AdminReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AdminModuleScreen(
      title: l10n.adminReportsTitle,
      description: l10n.adminReportsDescription,
    );
  }
}
