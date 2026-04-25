import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/environment_config.dart';
import '../../features/admin/data/providers/admin_repository_provider.dart';
import '../../features/admin/data/providers/admin_audit_repository_provider.dart';
import '../../features/admin/data/providers/admin_balances_repository_provider.dart';
import '../../features/admin/data/providers/admin_driver_vehicle_assignment_repository_provider.dart';
import '../../features/admin/data/providers/admin_manager_permissions_repository_provider.dart';
import '../../features/admin/data/providers/admin_transport_type_repository_provider.dart';
import '../../features/admin/data/providers/admin_users_repository_provider.dart';
import '../../features/admin/application/providers/admin_domain_providers.dart';
import '../../features/admin/application/providers/admin_audit_domain_providers.dart';
import '../../features/admin/application/providers/admin_balances_domain_providers.dart';
import '../../features/admin/application/providers/admin_driver_vehicle_assignment_domain_providers.dart';
import '../../features/admin/application/providers/admin_manager_permissions_domain_providers.dart';
import '../../features/admin/application/providers/admin_transport_type_domain_providers.dart';
import '../../features/admin/application/providers/admin_users_domain_providers.dart';
import '../../features/auth/data/providers/auth_repository_provider.dart';
import '../../features/auth/data/providers/user_profile_repository_provider.dart';
import '../../features/auth/application/providers/auth_domain_providers.dart';
import '../../features/auth/application/providers/user_profile_domain_providers.dart';
import '../../features/client/data/providers/balance_repository_provider.dart';
import '../../features/client/data/providers/client_repository_provider.dart';
import '../../features/client/data/providers/location_repository_provider.dart';
import '../../features/client/data/providers/places_repository_provider.dart';
import '../../features/client/data/providers/transport_type_repository_provider.dart';
import '../../features/client/application/providers/client_domain_providers.dart';
import '../../features/chat/application/providers/chat_domain_providers.dart';
import '../../features/chat/data/providers/chat_repository_provider.dart';
import '../../features/currency/application/providers/currency_fx_domain_providers.dart';
import '../../features/currency/data/providers/currency_fx_repository_provider.dart';
import '../../features/driver/data/providers/driver_repository_provider.dart';
import '../../features/driver/data/providers/driver_device_location_repository_provider.dart';
import '../../features/driver/data/providers/driver_heartbeat_store_provider.dart';
import '../../features/driver/data/providers/driver_location_repository_provider.dart';
import '../../features/driver/data/providers/driver_presence_store_provider.dart';
import '../../features/driver/data/providers/driver_status_store_provider.dart';
import '../../features/driver/data/providers/driver_tracking_permission_service_provider.dart';
import '../../features/driver/data/repositories/dev_driver_device_location_repository_decorator.dart';
import '../../features/driver/application/providers/driver_domain_providers.dart';
import '../../features/events/data/providers/scheduled_event_id_generator_provider.dart';
import '../../features/events/data/providers/scheduled_event_repository_provider.dart';
import '../../features/events/application/providers/events_domain_providers.dart';
import '../../features/fleet/data/providers/vehicle_id_generator_provider.dart';
import '../../features/fleet/data/providers/vehicle_repository_provider.dart';
import '../../features/fleet/application/providers/vehicle_domain_providers.dart';
import '../../features/onboarding/data/providers/onboarding_repository_provider.dart';
import '../../features/onboarding/application/providers/onboarding_domain_providers.dart';
import '../../features/notifications/data/providers/notification_token_repository_provider.dart';
import '../../features/notifications/data/providers/notification_event_repository_provider.dart';
import '../../features/notifications/application/providers/notification_domain_providers.dart';
import '../../features/pricing/data/providers/pricing_repository_provider.dart';
import '../../features/pricing/data/providers/pricing_schedule_repository_provider.dart';
import '../../features/pricing/data/providers/current_tariff_repository_provider.dart';
import '../../features/pricing/data/providers/special_day_repository_provider.dart';
import '../../features/pricing/data/providers/tariff_repository_provider.dart';
import '../../features/pricing/application/providers/pricing_domain_providers.dart';
import '../../features/reports/data/providers/reports_repository_provider.dart';
import '../../features/reports/data/providers/report_csv_share_service_provider.dart';
import '../../features/reports/data/providers/report_export_file_service_provider.dart';
import '../../features/reports/data/providers/report_export_serializer_provider.dart';
import '../../features/reports/data/providers/trip_explorer_repository_provider.dart';
import '../../features/reports/data/providers/client_statement_repository_provider.dart';
import '../../features/reports/application/providers/reports_domain_providers.dart';
import '../../features/support/application/providers/support_domain_providers.dart';
import '../../features/support/data/providers/support_config_repository_provider.dart';
import '../../features/support/data/providers/support_request_repository_provider.dart';
import '../../features/trip_packages/application/providers/trip_package_domain_providers.dart';
import '../../features/trip_packages/data/providers/trip_package_repository_provider.dart';
import '../../features/trips/data/providers/trips_repository_provider.dart';
import '../../features/trips/data/providers/trip_event_repository_provider.dart';
import '../../features/trips/data/providers/trip_assignment_repository_provider.dart';
import '../../features/trips/data/providers/trip_id_generator_provider.dart';
import '../../features/trips/data/providers/trip_route_repository_provider.dart';
import '../../features/trips/data/providers/trip_repository_provider.dart';
import '../../features/trips/data/providers/trip_receipt_pdf_share_service_provider.dart';
import '../../features/trips/data/providers/trip_cancellation_settings_repository_provider.dart';
import '../../features/trips/data/providers/trip_path_repository_provider.dart';
import '../../features/trips/data/providers/trip_navigation_repository_provider.dart';
import '../../features/trips/data/providers/trip_driver_contact_repository_provider.dart';
import '../../features/trips/data/providers/reservation_id_generator_provider.dart';
import '../../features/trips/data/providers/reservation_repository_provider.dart';
import '../../features/trips/application/providers/reservation_domain_providers.dart';
import '../../features/trips/application/providers/trips_domain_providers.dart';
import '../../core/services/providers/connectivity_service_provider.dart';
import '../../core/services/providers/crash_reporting_service_provider.dart';
import '../../core/services/providers/local_notification_service_provider.dart';
import '../../core/services/providers/analytics_service_provider.dart';
import '../../core/services/providers/screen_awake_service_provider.dart';
import '../../core/services/providers/driver_location_simulation_preferences_service_provider.dart';
import '../../core/data/device/providers/screen_awake_service_provider.dart';
import '../../core/data/network/providers/connectivity_service_provider.dart';
import '../../core/data/firebase/providers/firebase_analytics_service_provider.dart';
import '../../core/data/firebase/providers/firebase_crash_reporting_service_provider.dart';
import '../../core/data/notifications/providers/flutter_local_notification_service_provider.dart';

List<Override> buildProviderOverrides() {
  return <Override>[
    analyticsServiceProvider.overrideWith((ref) {
      return ref.watch(analyticsServiceImplementationProvider);
    }),
    crashReportingServiceProvider.overrideWith((ref) {
      return ref.watch(crashReportingServiceImplementationProvider);
    }),
    connectivityServiceProvider.overrideWith((ref) {
      return ref.watch(connectivityServiceImplementationProvider);
    }),
    localNotificationServiceProvider.overrideWith((ref) {
      return ref.watch(localNotificationServiceImplementationProvider);
    }),
    screenAwakeServiceProvider.overrideWith((ref) {
      return ref.watch(screenAwakeServiceImplementationProvider);
    }),
    adminRepositoryProvider.overrideWith((ref) {
      return ref.watch(adminRepositoryImplementationProvider);
    }),
    adminAuditRepositoryProvider.overrideWith((ref) {
      return ref.watch(adminAuditRepositoryImplementationProvider);
    }),
    adminUsersRepositoryProvider.overrideWith((ref) {
      return ref.watch(adminUsersRepositoryImplementationProvider);
    }),
    adminBalancesRepositoryProvider.overrideWith((ref) {
      return ref.watch(adminBalancesRepositoryImplementationProvider);
    }),
    adminDriverVehicleAssignmentRepositoryProvider.overrideWith((ref) {
      return ref.watch(
        adminDriverVehicleAssignmentRepositoryImplementationProvider,
      );
    }),
    adminManagerPermissionsRepositoryProvider.overrideWith((ref) {
      return ref.watch(
        adminManagerPermissionsRepositoryImplementationProvider,
      );
    }),
    adminTransportTypeRepositoryProvider.overrideWith((ref) {
      return ref.watch(adminTransportTypeRepositoryImplementationProvider);
    }),
    authRepositoryProvider.overrideWith((ref) {
      return ref.watch(authRepositoryImplementationProvider);
    }),
    userProfileRepositoryProvider.overrideWith((ref) {
      return ref.watch(userProfileRepositoryImplementationProvider);
    }),
    currencyFxRepositoryProvider.overrideWith((ref) {
      return ref.watch(currencyFxRepositoryImplementationProvider);
    }),
    clientRepositoryProvider.overrideWith((ref) {
      return ref.watch(clientRepositoryImplementationProvider);
    }),
    balanceRepositoryProvider.overrideWith((ref) {
      return ref.watch(balanceRepositoryImplementationProvider);
    }),
    placesRepositoryProvider.overrideWith((ref) {
      return ref.watch(placesRepositoryImplementationProvider);
    }),
    locationRepositoryProvider.overrideWith((ref) {
      return ref.watch(locationRepositoryImplementationProvider);
    }),
    transportTypeRepositoryProvider.overrideWith((ref) {
      return ref.watch(transportTypeRepositoryImplementationProvider);
    }),
    driverRepositoryProvider.overrideWith((ref) {
      return ref.watch(driverRepositoryImplementationProvider);
    }),
    driverLocationRepositoryProvider.overrideWith((ref) {
      return ref.watch(driverLocationRepositoryImplementationProvider);
    }),
    driverHeartbeatStoreProvider.overrideWith((ref) {
      return ref.watch(driverHeartbeatStoreImplementationProvider);
    }),
    driverDeviceLocationRepositoryProvider.overrideWith((ref) {
      final delegate = ref.watch(
        driverDeviceLocationRepositoryImplementationProvider,
      );
      if (!EnvironmentConfig.isDev && !kDebugMode) {
        return delegate;
      }
      return DevDriverDeviceLocationRepositoryDecorator(
        delegate: delegate,
        preferencesService: ref.watch(
          driverLocationSimulationPreferencesServiceProvider,
        ),
        readCurrentDriverId: () => ref.read(getCurrentUserIdProvider)(),
        watchActiveTripForDriver: (driverId) =>
            ref.read(watchActiveTripForDriverProvider)(driverId),
      );
    }),
    driverStatusStoreProvider.overrideWith((ref) {
      return ref.watch(driverStatusStoreImplementationProvider);
    }),
    driverPresenceStoreProvider.overrideWith((ref) {
      return ref.watch(driverPresenceStoreImplementationProvider);
    }),
    driverTrackingPermissionServiceProvider.overrideWith((ref) {
      return ref.watch(driverTrackingPermissionServiceImplementationProvider);
    }),
    scheduledEventRepositoryProvider.overrideWith((ref) {
      return ref.watch(scheduledEventRepositoryImplementationProvider);
    }),
    scheduledEventIdGeneratorProvider.overrideWith((ref) {
      return ref.watch(scheduledEventIdGeneratorImplementationProvider);
    }),
    vehicleRepositoryProvider.overrideWith((ref) {
      return ref.watch(vehicleRepositoryImplementationProvider);
    }),
    vehicleIdGeneratorProvider.overrideWith((ref) {
      return ref.watch(vehicleIdGeneratorImplementationProvider);
    }),
    onboardingRepositoryProvider.overrideWith((ref) {
      return ref.watch(onboardingRepositoryImplementationProvider);
    }),
    notificationTokenRepositoryProvider.overrideWith((ref) {
      return ref.watch(notificationTokenRepositoryImplementationProvider);
    }),
    notificationEventRepositoryProvider.overrideWith((ref) {
      return ref.watch(notificationEventRepositoryImplementationProvider);
    }),
    pricingRepositoryProvider.overrideWith((ref) {
      return ref.watch(pricingRepositoryImplementationProvider);
    }),
    pricingScheduleRepositoryProvider.overrideWith((ref) {
      return ref.watch(pricingScheduleRepositoryImplementationProvider);
    }),
    specialDayRepositoryProvider.overrideWith((ref) {
      return ref.watch(specialDayRepositoryImplementationProvider);
    }),
    tariffRepositoryProvider.overrideWith((ref) {
      return ref.watch(tariffRepositoryImplementationProvider);
    }),
    currentTariffRepositoryProvider.overrideWith((ref) {
      return ref.watch(currentTariffRepositoryImplementationProvider);
    }),
    reportsRepositoryProvider.overrideWith((ref) {
      return ref.watch(reportsRepositoryImplementationProvider);
    }),
    reportCsvShareServiceProvider.overrideWith((ref) {
      return ref.watch(reportCsvShareServiceImplementationProvider);
    }),
    reportExportFileServiceProvider.overrideWith((ref) {
      return ref.watch(reportExportFileServiceImplementationProvider);
    }),
    reportCsvSerializerProvider.overrideWith((ref) {
      return ref.watch(reportCsvSerializerImplementationProvider).serialize;
    }),
    reportXlsxSerializerProvider.overrideWith((ref) {
      return ref.watch(reportXlsxSerializerImplementationProvider).serialize;
    }),
    tripExplorerRepositoryProvider.overrideWith((ref) {
      return ref.watch(tripExplorerRepositoryImplementationProvider);
    }),
    clientStatementRepositoryProvider.overrideWith((ref) {
      return ref.watch(clientStatementRepositoryImplementationProvider);
    }),
    supportConfigRepositoryProvider.overrideWith((ref) {
      return ref.watch(supportConfigRepositoryImplementationProvider);
    }),
    supportRequestRepositoryProvider.overrideWith((ref) {
      return ref.watch(supportRequestRepositoryImplementationProvider);
    }),
    chatRepositoryProvider.overrideWith((ref) {
      return ref.watch(chatRepositoryImplementationProvider);
    }),
    tripPackageRepositoryProvider.overrideWith((ref) {
      return ref.watch(tripPackageRepositoryImplementationProvider);
    }),
    tripsRepositoryProvider.overrideWith((ref) {
      return ref.watch(tripsRepositoryImplementationProvider);
    }),
    tripAssignmentRepositoryProvider.overrideWith((ref) {
      return ref.watch(tripAssignmentRepositoryImplementationProvider);
    }),
    tripRouteRepositoryProvider.overrideWith((ref) {
      return ref.watch(tripRouteRepositoryImplementationProvider);
    }),
    tripReceiptPdfShareServiceProvider.overrideWith((ref) {
      return ref.watch(tripReceiptPdfShareServiceImplementationProvider);
    }),
    tripPathRepositoryProvider.overrideWith((ref) {
      return ref.watch(tripPathRepositoryImplementationProvider);
    }),
    tripNavigationRepositoryProvider.overrideWith((ref) {
      return ref.watch(tripNavigationRepositoryImplementationProvider);
    }),
    tripDriverContactRepositoryProvider.overrideWith((ref) {
      return ref.watch(tripDriverContactRepositoryImplementationProvider);
    }),
    tripRepositoryProvider.overrideWith((ref) {
      return ref.watch(tripRepositoryImplementationProvider);
    }),
    tripCancellationSettingsRepositoryProvider.overrideWith((ref) {
      return ref.watch(
        tripCancellationSettingsRepositoryImplementationProvider,
      );
    }),
    tripEventRepositoryProvider.overrideWith((ref) {
      return ref.watch(tripEventRepositoryImplementationProvider);
    }),
    tripIdGeneratorProvider.overrideWith((ref) {
      return ref.watch(tripIdGeneratorImplementationProvider);
    }),
    reservationRepositoryProvider.overrideWith((ref) {
      return ref.watch(reservationRepositoryImplementationProvider);
    }),
    reservationIdGeneratorProvider.overrideWith((ref) {
      return ref.watch(reservationIdGeneratorImplementationProvider);
    }),
  ];
}
