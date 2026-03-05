import 'app_routes.dart';

const Set<String> settingsShortcutLandingRoutes = <String>{
  AppRoutes.clientDashboard,
  AppRoutes.driverHome,
  AppRoutes.managerHome,
  AppRoutes.adminHome,
};

bool shouldShowSettingsShortcutForRoute(String? routeName) {
  if (routeName == null || routeName.trim().isEmpty) {
    return false;
  }
  return settingsShortcutLandingRoutes.contains(routeName);
}
