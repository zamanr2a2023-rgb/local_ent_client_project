import 'package:flutter/material.dart';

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
      title: 'Local Transport',
      theme: AppTheme.light(),
      initialRoute: AppRoutes.login,
      onGenerateRoute: router.onGenerateRoute,
      onUnknownRoute: router.onUnknownRoute,
    );
  }
}
