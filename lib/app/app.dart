import 'dart:developer' as developer;
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:local_transport/l10n/app_localizations.dart';

import '../features/auth/domain/entities/profile_role.dart';
import '../features/auth/presentation/screens/forgot_password_screen.dart';
import '../features/auth/presentation/screens/login_screen.dart';
import '../features/auth/presentation/screens/welcome_screen.dart';
import '../features/client/presentation/screens/client_dashboard_screen.dart';
import '../features/client/presentation/screens/client_reservation_destination_screen.dart';
import '../features/client/presentation/screens/client_reservation_form_screen.dart';
import '../features/client/presentation/screens/client_reservation_pickup_screen.dart';
import '../features/client/presentation/screens/client_reservation_transport_screen.dart';
import '../features/client/presentation/screens/client_reservations_screen.dart';
import '../features/client/presentation/screens/client_trip_destination_screen.dart';
import '../features/client/presentation/screens/client_trip_detail_screen.dart';
import '../features/client/presentation/screens/client_trip_current_screen.dart';
import '../features/client/presentation/screens/client_trip_next_step_screen.dart';
import '../features/client/presentation/screens/client_trip_pickup_screen.dart';
import '../features/client/presentation/screens/client_trip_preview_screen.dart';
import '../features/client/presentation/screens/client_trip_transport_screen.dart';
import '../features/client/presentation/screens/client_trip_waiting_screen.dart';
import '../features/client/presentation/screens/client_trips_screen.dart';
import '../features/driver/presentation/screens/driver_home_screen.dart';
import '../features/driver/presentation/screens/driver_active_trip_screen.dart';
import '../features/driver/presentation/screens/driver_daily_events_screen.dart';
import '../features/driver/presentation/screens/driver_trip_detail_screen.dart';
import '../features/driver/presentation/screens/driver_trips_screen.dart';
import '../features/admin/presentation/screens/admin_audit_screen.dart';
import '../features/admin/presentation/screens/admin_balances_screen.dart';
import '../features/admin/presentation/screens/admin_events_screen.dart';
import '../features/admin/presentation/screens/admin_fleet_screen.dart';
import '../features/admin/presentation/screens/admin_home_shell.dart';
import '../features/admin/presentation/screens/admin_reports_screen.dart';
import '../features/admin/presentation/screens/admin_tariffs_screen.dart';
import '../features/admin/presentation/screens/admin_transport_types_screen.dart';
import '../features/admin/presentation/screens/admin_users_screen.dart';
import '../features/manager/presentation/screens/manager_home_shell.dart';
import '../features/manager/presentation/screens/manager_trip_detail_screen.dart';
import '../features/manager/presentation/screens/manager_trips_screen.dart';
import '../features/onboarding/presentation/screens/onboarding_screen.dart';
import '../features/notifications/presentation/widgets/notification_banner_listener.dart';
import 'presentation/navigation/app_navigator_key.dart';
import 'presentation/widgets/auth_state_redirector.dart';
import 'presentation/widgets/connectivity_status_banner.dart';
import 'presentation/widgets/role_route_guard.dart';
import 'presentation/role_based_home_shell.dart';
import 'presentation/screens/settings_screen.dart';
import 'theme/app_colors.dart';
import 'theme/app_theme.dart';

class LocalTransportApp extends StatelessWidget {
  const LocalTransportApp({super.key});

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: !kIsWeb && Platform.isAndroid
            ? Brightness.dark
            : Brightness.light,
        systemNavigationBarColor: AppColors.surface,
        systemNavigationBarDividerColor: AppColors.divider,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
    );
    return MaterialApp(
      navigatorKey: AppNavigatorKey.root,
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: AppTheme.light(),
      builder: (context, child) {
        return AuthStateRedirector(
          child: ConnectivityStatusBanner(
            child: NotificationBannerListener(
              child: child ?? const SizedBox.shrink(),
            ),
          ),
        );
      },
      onGenerateRoute: (settings) {
        final name = settings.name;
        if (name != null && name.startsWith('/client/trips/')) {
          final tripId = name.replaceFirst('/client/trips/', '');
          if (tripId.isNotEmpty) {
            return MaterialPageRoute(
              builder: (_) => ClientTripDetailScreen(tripId: tripId),
              settings: settings,
            );
          }
        }
        if (name != null && name.startsWith('/driver/trips/')) {
          final tripId = name.replaceFirst('/driver/trips/', '');
          if (tripId.isNotEmpty) {
            return MaterialPageRoute(
              builder: (_) => DriverTripDetailScreen(tripId: tripId),
              settings: settings,
            );
          }
        }
        if (name != null && name.startsWith('/manager/trips/')) {
          final tripId = name.replaceFirst('/manager/trips/', '');
          if (tripId.isNotEmpty) {
            return MaterialPageRoute(
              builder: (_) => RoleRouteGuard(
                allowedRoles: const {ProfileRole.admin, ProfileRole.manager},
                child: ManagerTripDetailScreen(tripId: tripId),
              ),
              settings: settings,
            );
          }
        }
        return null;
      },
      onUnknownRoute: (settings) {
        developer.log(
          'Rota desconhecida: ${settings.name ?? 'sem nome'}.',
          name: 'LocalTransportApp',
        );
        return MaterialPageRoute(
          builder: (_) => const RoleBasedHomeShell(),
          settings: settings,
        );
      },
      initialRoute: '/role-router',
      routes: {
        '/admin/audit': (_) => const RoleRouteGuard(
          allowedRoles: {ProfileRole.admin},
          child: AdminAuditScreen(),
        ),
        '/admin/balances': (_) => const RoleRouteGuard(
          allowedRoles: {ProfileRole.admin},
          child: AdminBalancesScreen(),
        ),
        '/admin/events': (_) => const RoleRouteGuard(
          allowedRoles: {ProfileRole.admin},
          child: AdminEventsScreen(),
        ),
        '/admin/fleet': (_) => const RoleRouteGuard(
          allowedRoles: {ProfileRole.admin},
          child: AdminFleetScreen(),
        ),
        '/admin/home': (_) => const RoleRouteGuard(
          allowedRoles: {ProfileRole.admin},
          child: AdminHomeShell(),
        ),
        '/admin/reports': (_) => const RoleRouteGuard(
          allowedRoles: {ProfileRole.admin},
          child: AdminReportsScreen(),
        ),
        '/admin/tariffs': (_) => const RoleRouteGuard(
          allowedRoles: {ProfileRole.admin},
          child: AdminTariffsScreen(),
        ),
        '/admin/transport-types': (_) => const RoleRouteGuard(
          allowedRoles: {ProfileRole.admin},
          child: AdminTransportTypesScreen(),
        ),
        '/admin/users': (_) => const RoleRouteGuard(
          allowedRoles: {ProfileRole.admin},
          child: AdminUsersScreen(),
        ),
        '/client/dashboard': (_) => const ClientDashboardScreen(),
        '/client/reservations': (_) => const ClientReservationsScreen(),
        '/client/reservations/new': (_) => const ClientReservationFormScreen(),
        '/client/reservations/edit': (_) => const ClientReservationFormScreen(),
        '/client/reservations/pickup': (_) =>
            const ClientReservationPickupScreen(),
        '/client/reservations/destination': (_) =>
            const ClientReservationDestinationScreen(),
        '/client/reservations/transport': (_) =>
            const ClientReservationTransportScreen(),
        '/client/trips': (_) => const ClientTripsScreen(),
        '/client/trip/current': (_) => const ClientTripCurrentScreen(),
        '/client/trip/destination': (_) => const ClientTripDestinationScreen(),
        '/client/trip/pickup': (_) => const ClientTripPickupScreen(),
        '/client/trip/transport': (_) => const ClientTripTransportScreen(),
        '/client/trip/preview': (_) => const ClientTripPreviewScreen(),
        '/client/trip/confirm': (_) => const ClientTripNextStepScreen(),
        '/client/trip/waiting': (_) => const ClientTripWaitingScreen(),
        '/driver/daily-events': (_) => const DriverDailyEventsScreen(),
        '/driver/home': (_) => const DriverHomeScreen(),
        '/driver/trip/current': (_) => const DriverActiveTripScreen(),
        '/driver/trips': (_) => const DriverTripsScreen(),
        '/manager/home': (_) => const RoleRouteGuard(
          allowedRoles: {ProfileRole.admin, ProfileRole.manager},
          child: ManagerHomeShell(),
        ),
        '/manager/trips': (_) => const RoleRouteGuard(
          allowedRoles: {ProfileRole.admin, ProfileRole.manager},
          child: ManagerTripsScreen(),
        ),
        '/manager/drivers': (_) => const RoleRouteGuard(
          allowedRoles: {ProfileRole.admin, ProfileRole.manager},
          child: AdminUsersScreen(mode: AdminUsersScreenMode.managerRestricted),
        ),
        '/onboarding': (_) => const OnboardingScreen(),
        '/welcome': (_) => const WelcomeScreen(),
        '/login': (_) => const LoginScreen(),
        '/forgot-password': (_) => const ForgotPasswordScreen(),
        '/settings': (_) => const SettingsScreen(),
        '/role-router': (_) => const RoleBasedHomeShell(),
      },
    );
  }
}
