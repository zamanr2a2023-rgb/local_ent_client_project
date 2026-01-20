import 'package:flutter/material.dart';

import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/home/presentation/screens/client_map_flow_screen.dart';
import '../../features/onboarding/presentation/screens/onboarding_screen.dart';
import '../../features/location/domain/entities/saved_location.dart';
import '../../features/shell/presentation/screens/admin_shell_screen.dart';
import '../../features/shell/presentation/screens/client_shell_screen.dart';
import '../../features/shell/presentation/screens/driver_shell_screen.dart';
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
      case AppRoutes.clientHome:
        return _buildRoute(
          name: AppRoutes.clientHome,
          titleBuilder: (context) => context.l10n.routeClientHomeTitle,
          body: const ClientShellScreen(),
          showAppBar: false,
        );
      case AppRoutes.clientMap:
        final initialDestination = settings.arguments is SavedLocation
            ? settings.arguments as SavedLocation
            : null;
        return _buildRoute(
          name: AppRoutes.clientMap,
          titleBuilder: (context) => context.l10n.routeClientHomeTitle,
          body: ClientMapFlowScreen(
            initialDestination: initialDestination,
          ),
          showAppBar: false,
        );
      case AppRoutes.driverHome:
        return _buildRoute(
          name: AppRoutes.driverHome,
          titleBuilder: (context) => context.l10n.routeDriverHomeTitle,
          body: const DriverShellScreen(),
          showAppBar: false,
        );
      case AppRoutes.adminHome:
        return _buildRoute(
          name: AppRoutes.adminHome,
          titleBuilder: (context) => context.l10n.routeAdminHomeTitle,
          body: const AdminShellScreen(),
          showAppBar: false,
        );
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
      AppRoutes.clientHome => const <AppRole>{AppRole.client},
      AppRoutes.clientMap => const <AppRole>{AppRole.client},
      AppRoutes.driverHome => const <AppRole>{AppRole.driver},
      AppRoutes.adminHome => const <AppRole>{AppRole.admin},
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
      case AppRoutes.clientHome:
        return _buildRoute(
          name: AppRoutes.clientHome,
          titleBuilder: (context) => context.l10n.routeClientHomeTitle,
          body: const ClientShellScreen(),
          showAppBar: false,
        );
      case AppRoutes.clientMap:
        return _buildRoute(
          name: AppRoutes.clientMap,
          titleBuilder: (context) => context.l10n.routeClientHomeTitle,
          body: const ClientMapFlowScreen(),
          showAppBar: false,
        );
      case AppRoutes.driverHome:
        return _buildRoute(
          name: AppRoutes.driverHome,
          titleBuilder: (context) => context.l10n.routeDriverHomeTitle,
          body: const DriverShellScreen(),
          showAppBar: false,
        );
      case AppRoutes.adminHome:
        return _buildRoute(
          name: AppRoutes.adminHome,
          titleBuilder: (context) => context.l10n.routeAdminHomeTitle,
          body: const AdminShellScreen(),
          showAppBar: false,
        );
    }

    return _buildUnknownRoute();
  }

  String _initialRoute() {
    switch (role) {
      case AppRole.guest:
        return AppRoutes.login;
      case AppRole.client:
        return AppRoutes.clientHome;
      case AppRole.driver:
        return AppRoutes.driverHome;
      case AppRole.admin:
        return AppRoutes.adminHome;
    }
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
