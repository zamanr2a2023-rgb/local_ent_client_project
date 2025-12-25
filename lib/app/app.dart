import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';

import 'l10n/app_localizations_ext.dart';
import 'router/app_role.dart';
import 'router/app_router.dart';
import 'router/routes.dart';
import 'theme/app_theme.dart';

class LocalTransportApp extends StatelessWidget {
  const LocalTransportApp({super.key});

  @override
  Widget build(BuildContext context) {
    const role = AppRole.client;
    final router = AppRouter(role: role);

    debugPrint('LocalTransportApp: initializing with role=$role');

    return MaterialApp(
      onGenerateTitle: (context) => context.l10n.appTitle,
      theme: AppTheme.light(),
      initialRoute: AppRoutes.root,
      onGenerateRoute: router.onGenerateRoute,
      onUnknownRoute: router.onUnknownRoute,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    );
  }
}
