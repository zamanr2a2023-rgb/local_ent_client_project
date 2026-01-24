import 'package:flutter/material.dart';
import 'package:local_transport/l10n/app_localizations.dart';

import 'admin_module_screen.dart';

class AdminTariffsScreen extends StatelessWidget {
  const AdminTariffsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AdminModuleScreen(
      title: l10n.adminTariffsTitle,
      description: l10n.adminTariffsDescription,
    );
  }
}
