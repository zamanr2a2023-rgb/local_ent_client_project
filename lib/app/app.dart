import 'dart:developer' as developer;
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:local_transport/l10n/app_localizations.dart';

import '../features/auth/domain/entities/profile_role.dart';
import '../features/auth/domain/entities/manager_permission.dart';
import '../features/auth/presentation/screens/change_password_screen.dart';
import '../features/auth/presentation/screens/forgot_password_screen.dart';
import '../features/auth/presentation/screens/login_screen.dart';
import '../features/auth/presentation/screens/welcome_screen.dart';
import '../features/client/presentation/screens/client_dashboard_screen.dart';
import '../features/client/presentation/screens/client_trip_destination_screen.dart';
import '../features/client/presentation/screens/client_trip_detail_screen.dart';
import '../features/client/presentation/screens/client_trip_completion_screen.dart';
import '../features/client/presentation/screens/client_trip_current_screen.dart';
import '../features/client/presentation/screens/client_trip_next_step_screen.dart';
import '../features/client/presentation/screens/client_trip_pickup_screen.dart';
import '../features/client/presentation/screens/client_trip_preview_screen.dart';
import '../features/client/presentation/screens/client_trip_transport_screen.dart';
import '../features/client/presentation/screens/client_trip_waiting_screen.dart';
import '../features/client/presentation/screens/client_trips_screen.dart';
import '../features/trip_packages/presentation/screens/client_trip_package_booking_detail_screen.dart';
import '../features/trip_packages/presentation/screens/client_trip_package_detail_screen.dart';
import '../features/trip_packages/presentation/screens/client_trip_packages_screen.dart';
import '../features/trip_packages/presentation/screens/trip_package_workspace_screen.dart';
import '../features/driver/presentation/screens/driver_home_screen.dart';
import '../features/driver/presentation/screens/driver_active_trip_screen.dart';
import '../features/driver/presentation/screens/driver_daily_events_screen.dart';
import '../features/driver/presentation/screens/driver_trip_completion_screen.dart';
import '../features/driver/presentation/screens/driver_trip_detail_screen.dart';
import '../features/driver/presentation/screens/driver_trips_screen.dart';
import '../features/driver/presentation/widgets/driver_background_tracking_runtime_binder.dart';
import '../features/admin/presentation/screens/admin_audit_screen.dart';
import '../features/admin/presentation/screens/admin_balances_screen.dart';
import '../features/admin/presentation/screens/admin_currency_settings_screen.dart';
import '../features/admin/presentation/screens/admin_events_screen.dart';
import '../features/admin/presentation/screens/admin_fleet_screen.dart';
import '../features/admin/presentation/screens/admin_home_shell.dart';
import '../features/admin/presentation/screens/admin_manager_permissions_screen.dart';
import '../features/admin/presentation/screens/operational_reservation_form_screen.dart';
import '../features/admin/presentation/screens/operational_reservations_screen.dart';
import '../features/admin/presentation/screens/admin_reports_screen.dart';
import '../features/admin/presentation/screens/admin_support_settings_screen.dart';
import '../features/admin/presentation/screens/admin_tariffs_screen.dart';
import '../features/admin/presentation/screens/admin_transport_types_screen.dart';
import '../features/admin/presentation/screens/admin_users_screen.dart';
import '../features/admin/presentation/screens/support_requests_screen.dart';
import '../features/chat/presentation/screens/client_trip_chat_screen.dart';
import '../features/chat/presentation/screens/driver_trip_chat_screen.dart';
import '../features/chat/presentation/screens/ops_chat_thread_screen.dart';
import '../features/chat/presentation/screens/ops_chats_screen.dart';
import '../features/support/presentation/screens/client_support_ticket_screen.dart';
import '../features/manager/presentation/screens/manager_home_shell.dart';
import '../features/manager/presentation/screens/manager_trip_detail_screen.dart';
import '../features/manager/presentation/screens/manager_trips_screen.dart';
import '../features/onboarding/presentation/screens/onboarding_screen.dart';
import '../features/notifications/presentation/widgets/notification_banner_listener.dart';
import '../features/notifications/presentation/widgets/notification_open_listener.dart';
import '../features/operational_incidents/presentation/screens/operational_incident_detail_screen.dart';
import '../features/operational_incidents/presentation/screens/operational_incidents_screen.dart';
import '../features/operational_incidents/presentation/screens/operational_monitoring_settings_screen.dart';
import '../features/trips/presentation/models/trip_completion_route_args.dart';
import 'presentation/navigation/app_analytics_route_observer_provider.dart';
import 'presentation/navigation/initial_route_override_provider.dart';
import 'presentation/navigation/app_navigator_key.dart';
import 'presentation/navigation/app_routes.dart';
import 'presentation/providers/display_currency_controller.dart';
import 'presentation/providers/language_controller.dart';
import 'presentation/widgets/app_telemetry_session_binder.dart';
import 'presentation/widgets/auth_state_redirector.dart';
import 'presentation/widgets/connectivity_status_banner.dart';
import 'presentation/widgets/manager_permission_route_guard.dart';
import 'presentation/widgets/manager_permissions_lifecycle_binder.dart';
import 'presentation/widgets/realtime_db_auth_session_binder.dart';
import 'presentation/widgets/role_route_guard.dart';
import 'presentation/role_based_home_shell.dart';
import 'presentation/screens/settings_screen.dart';
import '../core/localization/app_locale_resolution.dart';
import '../core/localization/app_locale_runtime.dart';
import '../core/localization/supported_app_locales.dart';
import 'theme/app_colors.dart';
import 'theme/app_theme.dart';

class LocalTransportApp extends ConsumerWidget {
  const LocalTransportApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final languageState = ref.watch(languageControllerProvider);
    final appAnalyticsRouteObserver = ref.watch(
      appAnalyticsRouteObserverProvider,
    );
    final initialRouteOverride = ref.watch(initialRouteOverrideProvider);
    ref.watch(displayCurrencyControllerProvider);
    ref.watch(currencyFormatterRuntimeBinderProvider);
    final localeOverride = languageState.valueOrNull;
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
      navigatorObservers: <NavigatorObserver>[appAnalyticsRouteObserver],
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: SupportedAppLocales.values,
      locale: localeOverride,
      localeListResolutionCallback: (deviceLocales, supportedLocales) {
        final resolvedLocale = localeOverride == null
            ? resolveAppLocaleFromDevice(deviceLocales)
            : resolveSupportedAppLocale(localeOverride);
        AppLocaleRuntime.setEffectiveLocale(resolvedLocale);
        return resolvedLocale;
      },
      theme: AppTheme.light(),
      builder: (context, child) {
        return ManagerPermissionsLifecycleBinder(
          child: DriverBackgroundTrackingRuntimeBinder(
            child: RealtimeDbAuthSessionBinder(
              child: AppTelemetrySessionBinder(
                child: AuthStateRedirector(
                  child: ConnectivityStatusBanner(
                    child: NotificationOpenListener(
                      child: NotificationBannerListener(
                        child: child ?? const SizedBox.shrink(),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
      onGenerateRoute: (settings) {
        final clientTripId = AppRoutes.parseClientTripDetail(settings.name);
        if (clientTripId != null) {
          return MaterialPageRoute(
            builder: (_) => ClientTripDetailScreen(tripId: clientTripId),
            settings: settings,
          );
        }

        if (settings.name == AppRoutes.clientTripCompletion) {
          final args = settings.arguments;
          if (args is TripCompletionRouteArgs) {
            return MaterialPageRoute(
              builder: (_) => ClientTripCompletionScreen(args: args),
              settings: settings,
            );
          }
          developer.log(
            'Rota de conclusão do cliente sem argumentos válidos.',
            name: 'LocalTransportApp',
            level: 1000,
          );
          return MaterialPageRoute(
            builder: (_) => const ClientTripCompletionScreen(
              args: TripCompletionRouteArgs(tripId: ''),
            ),
            settings: settings,
          );
        }

        if (settings.name == AppRoutes.driverTripCompletion) {
          final args = settings.arguments;
          if (args is TripCompletionRouteArgs) {
            return MaterialPageRoute(
              builder: (_) => DriverTripCompletionScreen(args: args),
              settings: settings,
            );
          }
          developer.log(
            'Rota de conclusão do motorista sem argumentos válidos.',
            name: 'LocalTransportApp',
            level: 1000,
          );
          return MaterialPageRoute(
            builder: (_) => const DriverTripCompletionScreen(
              args: TripCompletionRouteArgs(tripId: ''),
            ),
            settings: settings,
          );
        }

        final driverTripId = AppRoutes.parseDriverTripDetail(settings.name);
        if (driverTripId != null) {
          return MaterialPageRoute(
            builder: (_) => DriverTripDetailScreen(tripId: driverTripId),
            settings: settings,
          );
        }

        final clientTripPackageId = AppRoutes.parseClientTripPackageDetail(
          settings.name,
        );
        if (clientTripPackageId != null) {
          return MaterialPageRoute(
            builder: (_) =>
                ClientTripPackageDetailScreen(packageId: clientTripPackageId),
            settings: settings,
          );
        }

        final clientTripPackageBookingId =
            AppRoutes.parseClientTripPackageBookingDetail(settings.name);
        if (clientTripPackageBookingId != null) {
          return MaterialPageRoute(
            builder: (_) => ClientTripPackageBookingDetailScreen(
              bookingId: clientTripPackageBookingId,
            ),
            settings: settings,
          );
        }

        final managerTripId = AppRoutes.parseManagerTripDetail(settings.name);
        if (managerTripId != null) {
          return MaterialPageRoute(
            builder: (_) => RoleRouteGuard(
              allowedRoles: const {ProfileRole.admin, ProfileRole.manager},
              child: ManagerPermissionRouteGuard(
                permission: ManagerPermission.viewTrips,
                child: ManagerTripDetailScreen(tripId: managerTripId),
              ),
            ),
            settings: settings,
          );
        }

        final opsChatThreadId = AppRoutes.parseOpsChatDetail(settings.name);
        if (opsChatThreadId != null) {
          return MaterialPageRoute(
            builder: (_) => RoleRouteGuard(
              allowedRoles: const {ProfileRole.admin, ProfileRole.manager},
              child: ManagerPermissionRouteGuard(
                permission: ManagerPermission.manageClientChats,
                child: OpsChatThreadScreen(threadId: opsChatThreadId),
              ),
            ),
            settings: settings,
          );
        }

        final adminOperationalIncidentId =
            AppRoutes.parseAdminOperationalIncidentDetail(settings.name);
        if (adminOperationalIncidentId != null) {
          return MaterialPageRoute(
            builder: (_) => RoleRouteGuard(
              allowedRoles: const {ProfileRole.admin},
              child: OperationalIncidentDetailScreen(
                incidentId: adminOperationalIncidentId,
              ),
            ),
            settings: settings,
          );
        }

        final managerOperationalIncidentId =
            AppRoutes.parseManagerOperationalIncidentDetail(settings.name);
        if (managerOperationalIncidentId != null) {
          return MaterialPageRoute(
            builder: (_) => RoleRouteGuard(
              allowedRoles: const {ProfileRole.admin, ProfileRole.manager},
              child: ManagerPermissionRouteGuard(
                permission: ManagerPermission.viewTrips,
                child: ManagerPermissionRouteGuard(
                  permission: ManagerPermission.viewDrivers,
                  child: OperationalIncidentDetailScreen(
                    incidentId: managerOperationalIncidentId,
                    isManagerView: true,
                  ),
                ),
              ),
            ),
            settings: settings,
          );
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
      initialRoute: initialRouteOverride ?? AppRoutes.roleRouter,
      routes: {
        AppRoutes.adminAudit: (_) => const RoleRouteGuard(
          allowedRoles: {ProfileRole.admin},
          child: AdminAuditScreen(),
        ),
        AppRoutes.adminBalances: (_) => const RoleRouteGuard(
          allowedRoles: {ProfileRole.admin},
          child: AdminBalancesScreen(),
        ),
        AppRoutes.adminCurrencySettings: (_) => const RoleRouteGuard(
          allowedRoles: {ProfileRole.admin},
          child: AdminCurrencySettingsScreen(),
        ),
        AppRoutes.adminEvents: (_) => const RoleRouteGuard(
          allowedRoles: {ProfileRole.admin},
          child: AdminEventsScreen(),
        ),
        AppRoutes.adminFleet: (_) => const RoleRouteGuard(
          allowedRoles: {ProfileRole.admin},
          child: AdminFleetScreen(),
        ),
        AppRoutes.adminHome: (_) => const RoleRouteGuard(
          allowedRoles: {ProfileRole.admin},
          child: AdminHomeShell(),
        ),
        AppRoutes.adminManagerPermissions: (_) => const RoleRouteGuard(
          allowedRoles: {ProfileRole.admin},
          child: AdminManagerPermissionsScreen(),
        ),
        AppRoutes.adminOperationalIncidents: (_) => const RoleRouteGuard(
          allowedRoles: {ProfileRole.admin},
          child: OperationalIncidentsScreen(),
        ),
        AppRoutes.adminOperationalMonitoringSettings: (_) =>
            const RoleRouteGuard(
              allowedRoles: {ProfileRole.admin},
              child: OperationalMonitoringSettingsScreen(),
            ),
        AppRoutes.adminReports: (_) => const RoleRouteGuard(
          allowedRoles: {ProfileRole.admin},
          child: AdminReportsScreen(),
        ),
        AppRoutes.adminSupportSettings: (_) => const RoleRouteGuard(
          allowedRoles: {ProfileRole.admin},
          child: AdminSupportSettingsScreen(),
        ),
        AppRoutes.adminTariffs: (_) => const RoleRouteGuard(
          allowedRoles: {ProfileRole.admin},
          child: AdminTariffsScreen(),
        ),
        AppRoutes.adminTripPackages: (_) => const RoleRouteGuard(
          allowedRoles: {ProfileRole.admin},
          child: TripPackageWorkspaceScreen(),
        ),
        AppRoutes.adminTransportTypes: (_) => const RoleRouteGuard(
          allowedRoles: {ProfileRole.admin},
          child: AdminTransportTypesScreen(),
        ),
        AppRoutes.adminUsers: (_) => const RoleRouteGuard(
          allowedRoles: {ProfileRole.admin},
          child: AdminUsersScreen(),
        ),
        AppRoutes.clientDashboard: (_) => const ClientDashboardScreen(),
        AppRoutes.clientSupportChat: (_) => const RoleRouteGuard(
          allowedRoles: {ProfileRole.client},
          child: ClientSupportTicketScreen(),
        ),
        AppRoutes.clientTripChat: (_) => const RoleRouteGuard(
          allowedRoles: {ProfileRole.client},
          child: ClientTripChatScreen(),
        ),
        AppRoutes.clientTripPackages: (_) => const ClientTripPackagesScreen(),
        AppRoutes.clientTrips: (_) => const ClientTripsScreen(),
        AppRoutes.clientTripCurrent: (_) => const ClientTripCurrentScreen(),
        AppRoutes.clientTripDestination: (_) =>
            const ClientTripDestinationScreen(),
        AppRoutes.clientTripPickup: (_) => const ClientTripPickupScreen(),
        AppRoutes.clientTripTransport: (_) => const ClientTripTransportScreen(),
        AppRoutes.clientTripPreview: (_) => const ClientTripPreviewScreen(),
        AppRoutes.clientTripConfirm: (_) => const ClientTripNextStepScreen(),
        AppRoutes.clientTripWaiting: (_) => const ClientTripWaitingScreen(),
        AppRoutes.driverDailyEvents: (_) => const DriverDailyEventsScreen(),
        AppRoutes.driverHome: (_) => const DriverHomeScreen(),
        AppRoutes.driverTripChat: (_) => const RoleRouteGuard(
          allowedRoles: {ProfileRole.driver},
          child: DriverTripChatScreen(),
        ),
        AppRoutes.driverTripCurrent: (_) => const DriverActiveTripScreen(),
        AppRoutes.driverTrips: (_) => const DriverTripsScreen(),
        AppRoutes.managerHome: (_) => const RoleRouteGuard(
          allowedRoles: {ProfileRole.admin, ProfileRole.manager},
          child: ManagerHomeShell(),
        ),
        AppRoutes.managerTrips: (_) => const RoleRouteGuard(
          allowedRoles: {ProfileRole.admin, ProfileRole.manager},
          child: ManagerPermissionRouteGuard(
            permission: ManagerPermission.viewTrips,
            child: ManagerTripsScreen(),
          ),
        ),
        AppRoutes.managerDrivers: (_) => const RoleRouteGuard(
          allowedRoles: {ProfileRole.admin, ProfileRole.manager},
          child: ManagerPermissionRouteGuard(
            permission: ManagerPermission.viewDrivers,
            child: AdminUsersScreen(
              mode: AdminUsersScreenMode.managerRestricted,
            ),
          ),
        ),
        AppRoutes.managerReports: (_) => const RoleRouteGuard(
          allowedRoles: {ProfileRole.admin, ProfileRole.manager},
          child: ManagerPermissionRouteGuard(
            permission: ManagerPermission.viewReports,
            child: AdminReportsScreen(),
          ),
        ),
        AppRoutes.managerTariffs: (_) => const RoleRouteGuard(
          allowedRoles: {ProfileRole.admin, ProfileRole.manager},
          child: ManagerPermissionRouteGuard(
            permission: ManagerPermission.manageTariffs,
            child: AdminTariffsScreen(),
          ),
        ),
        AppRoutes.managerAudit: (_) => const RoleRouteGuard(
          allowedRoles: {ProfileRole.admin, ProfileRole.manager},
          child: ManagerPermissionRouteGuard(
            permission: ManagerPermission.viewAudit,
            child: AdminAuditScreen(),
          ),
        ),
        AppRoutes.managerOperationalIncidents: (_) => const RoleRouteGuard(
          allowedRoles: {ProfileRole.admin, ProfileRole.manager},
          child: ManagerPermissionRouteGuard(
            permission: ManagerPermission.viewTrips,
            child: ManagerPermissionRouteGuard(
              permission: ManagerPermission.viewDrivers,
              child: OperationalIncidentsScreen(isManagerView: true),
            ),
          ),
        ),
        AppRoutes.managerOperationalMonitoringSettings: (_) =>
            const RoleRouteGuard(
              allowedRoles: {ProfileRole.admin, ProfileRole.manager},
              child: ManagerPermissionRouteGuard(
                permission: ManagerPermission.updateTripSupport,
                child: OperationalMonitoringSettingsScreen(),
              ),
            ),
        AppRoutes.managerEvents: (_) => const RoleRouteGuard(
          allowedRoles: {ProfileRole.admin, ProfileRole.manager},
          child: ManagerPermissionRouteGuard(
            permission: ManagerPermission.manageEvents,
            child: AdminEventsScreen(),
          ),
        ),
        AppRoutes.managerTripPackages: (_) => const RoleRouteGuard(
          allowedRoles: {ProfileRole.admin, ProfileRole.manager},
          child: ManagerPermissionRouteGuard(
            permission: ManagerPermission.manageTripPackages,
            child: TripPackageWorkspaceScreen(),
          ),
        ),
        AppRoutes.onboarding: (_) => const OnboardingScreen(),
        AppRoutes.welcome: (_) => const WelcomeScreen(),
        AppRoutes.login: (_) => const LoginScreen(),
        AppRoutes.forgotPassword: (_) => const ForgotPasswordScreen(),
        AppRoutes.changePassword: (_) => const ChangePasswordScreen(),
        AppRoutes.supportRequests: (_) => const RoleRouteGuard(
          allowedRoles: {ProfileRole.admin, ProfileRole.manager},
          child: ManagerPermissionRouteGuard(
            permission: ManagerPermission.viewSupportRequests,
            child: SupportRequestsScreen(),
          ),
        ),
        AppRoutes.opsReservations: (_) => const _OperationalReservationsGuard(
          child: OperationalReservationsScreen(),
        ),
        AppRoutes.opsReservationsNew: (_) =>
            const _OperationalReservationsGuard(
              child: OperationalReservationFormScreen(),
            ),
        AppRoutes.opsReservationsEdit: (_) =>
            const _OperationalReservationsGuard(
              child: OperationalReservationFormScreen(),
            ),
        AppRoutes.opsChats: (_) => const RoleRouteGuard(
          allowedRoles: {ProfileRole.admin, ProfileRole.manager},
          child: ManagerPermissionRouteGuard(
            permission: ManagerPermission.manageClientChats,
            child: OpsChatsScreen(),
          ),
        ),
        AppRoutes.settings: (_) => const SettingsScreen(),
        AppRoutes.roleRouter: (_) => const RoleBasedHomeShell(),
      },
    );
  }
}

class _OperationalReservationsGuard extends StatelessWidget {
  const _OperationalReservationsGuard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return RoleRouteGuard(
      allowedRoles: const {ProfileRole.admin, ProfileRole.manager},
      child: ManagerPermissionRouteGuard(
        permission: ManagerPermission.viewTrips,
        child: ManagerPermissionRouteGuard(
          permission: ManagerPermission.viewDrivers,
          child: ManagerPermissionRouteGuard(
            permission: ManagerPermission.viewClients,
            child: child,
          ),
        ),
      ),
    );
  }
}
