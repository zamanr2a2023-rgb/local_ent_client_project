import 'package:flutter/material.dart';

import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/chat/presentation/pages/chat_page.dart';
import '../../features/client/presentation/pages/client_home_page.dart';
import '../../features/drivers/presentation/pages/driver_home_page.dart';
import '../../features/onboarding/presentation/screens/onboarding_screen.dart';
import '../../features/trips/presentation/pages/driver_incoming_request_page.dart';
import '../../features/trips/presentation/pages/payment_summary_page.dart';
import '../../features/trips/presentation/pages/ride_options_page.dart';
import '../../features/trips/presentation/pages/trip_rating_page.dart';
import '../../features/trips/presentation/pages/trip_request_page.dart';
import '../l10n/app_localizations_ext.dart';
import 'app_role.dart';
import 'routes.dart';

class AppRouter {
  AppRouter({required this.role});

  final AppRole role;

  Route<dynamic> onGenerateRoute(RouteSettings settings) {
    debugPrint('AppRouter: generating route ${settings.name}');

    final routeName = settings.name;
    if (routeName == null) {
      debugPrint('AppRouter: missing route name, falling back to unknown');
      return _buildUnknownRoute();
    }

    if (routeName == AppRoutes.root) {
      final target = _initialRoute();
      debugPrint('AppRouter: resolved root to $target for role=$role');
      return _buildRouteForTarget(target);
    }

    final effectiveRole = settings.arguments is AppRole
        ? settings.arguments as AppRole
        : role;
    if (!_isRouteAllowed(routeName, effectiveRole)) {
      debugPrint('AppRouter: role=$effectiveRole blocked from $routeName');
      return _buildRouteForTarget(AppRoutes.login);
    }

    switch (routeName) {
      case AppRoutes.onboarding:
        return _buildRoute(
          name: AppRoutes.onboarding,
          titleBuilder: (context) => context.l10n.routeOnboardingTitle,
          body: OnboardingScreen(role: effectiveRole),
          showAppBar: false,
        );
      case AppRoutes.login:
        return _buildRouteForTarget(AppRoutes.login);
    }

    return _buildUnknownRoute();
  }

  Route<dynamic> onUnknownRoute(RouteSettings settings) {
    debugPrint('AppRouter: unknown route ${settings.name}');
    return _buildUnknownRoute();
  }

  bool _isRouteAllowed(String routeName, AppRole effectiveRole) {
    if (routeName == AppRoutes.onboarding) {
      return true;
    }

    if (routeName == AppRoutes.login) {
      return true;
    }

    final allowedRoles = switch (routeName) {
      _ => const <AppRole>{},
    };

    return allowedRoles.contains(effectiveRole);
  }

  Route<dynamic> _buildRoute({
    required String name,
    required String Function(BuildContext) titleBuilder,
    required Widget body,
    bool showAppBar = true,
    bool resizeToAvoidBottomInset = true,
  }) {
    return MaterialPageRoute(
      settings: RouteSettings(name: name),
      builder: (context) => _AppScaffold(
        title: titleBuilder(context),
        body: body,
        showAppBar: showAppBar,
        resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      ),
    );
  }

  Route<dynamic> _buildRouteForTarget(String target) {
    switch (target) {
      case AppRoutes.onboarding:
        return _buildRoute(
          name: AppRoutes.onboarding,
          titleBuilder: (context) => context.l10n.routeOnboardingTitle,
          body: OnboardingScreen(role: role),
          showAppBar: false,
        );
      case AppRoutes.login:
        return _buildRoute(
          name: AppRoutes.login,
          titleBuilder: (context) => context.l10n.routeLoginTitle,
          body: const LoginScreen(),
          showAppBar: false,
        );
    }

    return _buildUnknownRoute();
  }

  String _initialRoute() {
    return AppRoutes.onboarding;
  }

  Route<dynamic> _buildUnknownRoute() {
    return MaterialPageRoute(
      builder: (context) => _AppScaffold(
        title: context.l10n.routeNotFoundTitle,
        body: Center(child: Text(context.l10n.routeNotFoundMessage)),
      ),
    );
  }
}

class _AppScaffold extends StatelessWidget {
  const _AppScaffold({
    required this.title,
    required this.body,
    this.showAppBar = true,
    this.resizeToAvoidBottomInset = true,
  });

  final String title;
  final Widget body;
  final bool showAppBar;
  final bool resizeToAvoidBottomInset;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: showAppBar ? AppBar(title: Text(title)) : null,
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      body: body,
    );
  }
}
