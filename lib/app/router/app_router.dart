import 'package:flutter/material.dart';

import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/drivers/presentation/pages/client_home_page.dart';
import '../../features/drivers/presentation/pages/driver_home_page.dart';
import '../../features/chat/presentation/pages/chat_page.dart';
import '../../features/trips/presentation/pages/driver_incoming_request_page.dart';
import 'routes.dart';

enum AppRole { guest, client, driver, admin, superAdmin }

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
      final target = _initialRouteForRole(role);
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
      case AppRoutes.login:
        return _buildRouteForTarget(AppRoutes.login);
      case AppRoutes.clientHome:
        return _buildRoute(
          name: AppRoutes.clientHome,
          title: 'Client Home',
          body: const ClientHomePage(),
        );
      case AppRoutes.driverHome:
        return _buildRoute(
          name: AppRoutes.driverHome,
          title: 'Driver Home',
          body: const DriverHomePage(),
        );
      case AppRoutes.driverRequests:
        return _buildRoute(
          name: AppRoutes.driverRequests,
          title: 'Incoming Requests',
          body: const DriverIncomingRequestPage(),
        );
      case AppRoutes.trip:
        return _buildRoute(
          name: AppRoutes.trip,
          title: 'Trip',
          body: const SizedBox.shrink(),
        );
      case AppRoutes.chat:
        final tripId = settings.arguments is String
            ? settings.arguments as String
            : null;
        return _buildRoute(
          name: AppRoutes.chat,
          title: 'Chat',
          body: tripId == null || tripId.isEmpty
              ? const _MissingChatTrip()
              : ChatPage(tripId: tripId),
        );
    }

    return _buildUnknownRoute();
  }

  Route<dynamic> onUnknownRoute(RouteSettings settings) {
    debugPrint('AppRouter: unknown route ${settings.name}');
    return _buildUnknownRoute();
  }

  bool _isRouteAllowed(String routeName, AppRole effectiveRole) {
    if (routeName == AppRoutes.login) {
      return true;
    }

    final allowedRoles = switch (routeName) {
      AppRoutes.clientHome => const {
        AppRole.client,
        AppRole.admin,
        AppRole.superAdmin,
      },
      AppRoutes.driverHome => const {
        AppRole.driver,
        AppRole.admin,
        AppRole.superAdmin,
      },
      AppRoutes.driverRequests => const {
        AppRole.driver,
        AppRole.admin,
        AppRole.superAdmin,
      },
      AppRoutes.trip => const {
        AppRole.client,
        AppRole.driver,
        AppRole.admin,
        AppRole.superAdmin,
      },
      AppRoutes.chat => const {
        AppRole.client,
        AppRole.driver,
        AppRole.admin,
        AppRole.superAdmin,
      },
      _ => const <AppRole>{},
    };

    return allowedRoles.contains(effectiveRole);
  }

  Route<dynamic> _buildRoute({
    required String name,
    required String title,
    required Widget body,
  }) {
    return MaterialPageRoute(
      settings: RouteSettings(name: name),
      builder: (_) => _AppScaffold(title: title, body: body),
    );
  }

  Route<dynamic> _buildRouteForTarget(String target) {
    switch (target) {
      case AppRoutes.login:
        return _buildRoute(
          name: AppRoutes.login,
          title: 'Login',
          body: const LoginScreen(),
        );
      case AppRoutes.clientHome:
        return _buildRoute(
          name: AppRoutes.clientHome,
          title: 'Client Home',
          body: const ClientHomePage(),
        );
      case AppRoutes.driverHome:
        return _buildRoute(
          name: AppRoutes.driverHome,
          title: 'Driver Home',
          body: const DriverHomePage(),
        );
      case AppRoutes.driverRequests:
        return _buildRoute(
          name: AppRoutes.driverRequests,
          title: 'Incoming Requests',
          body: const DriverIncomingRequestPage(),
        );
      case AppRoutes.trip:
        return _buildRoute(
          name: AppRoutes.trip,
          title: 'Trip',
          body: const SizedBox.shrink(),
        );
      case AppRoutes.chat:
        return _buildRoute(
          name: AppRoutes.chat,
          title: 'Chat',
          body: const _MissingChatTrip(),
        );
    }

    return _buildUnknownRoute();
  }

  String _initialRouteForRole(AppRole role) {
    return switch (role) {
      AppRole.client => AppRoutes.clientHome,
      AppRole.driver => AppRoutes.driverHome,
      AppRole.admin => AppRoutes.clientHome,
      AppRole.superAdmin => AppRoutes.clientHome,
      AppRole.guest => AppRoutes.login,
    };
  }

  Route<dynamic> _buildUnknownRoute() {
    return MaterialPageRoute(
      builder: (_) => const _AppScaffold(
        title: 'Not Found',
        body: Center(child: Text('The requested page was not found.')),
      ),
    );
  }
}

class _AppScaffold extends StatelessWidget {
  const _AppScaffold({required this.title, required this.body});

  final String title;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: body,
    );
  }
}

class _MissingChatTrip extends StatelessWidget {
  const _MissingChatTrip();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text('Chat is unavailable without an active trip.'),
    );
  }
}
