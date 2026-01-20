import 'dart:developer';

import 'package:get_it/get_it.dart';

import '../../features/auth/data/repositories/fake_auth_repository.dart';
import '../../features/auth/data/repositories/mock_auth_repository.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/repositories/session_repository.dart';
import '../../features/auth/domain/use_cases/get_current_user.dart';
import '../../features/auth/domain/use_cases/sign_in.dart';
import '../../features/auth/domain/use_cases/sign_out.dart';
import '../../features/auth/domain/use_cases/sign_in_session.dart';
import '../../features/auth/domain/use_cases/sign_out_session.dart';
import '../../features/auth/domain/use_cases/watch_session.dart';
import '../../features/billing/data/repositories/mock_balance_repository.dart';
import '../../features/billing/data/repositories/mock_pricing_repository.dart';
import '../../features/billing/domain/repositories/balance_repository.dart';
import '../../features/billing/domain/repositories/pricing_repository.dart';
import '../../features/billing/domain/rules/debt_limit_rule.dart';
import '../../features/billing/domain/use_cases/apply_charge.dart';
import '../../features/billing/domain/use_cases/can_client_request_trip.dart';
import '../../features/billing/domain/use_cases/compute_fare.dart';
import '../../features/fleet/data/repositories/mock_fleet_repository.dart';
import '../../features/fleet/domain/repositories/fleet_repository.dart';
import '../../features/fleet/domain/use_cases/fetch_vehicle.dart';
import '../../features/fleet/domain/use_cases/fetch_fleet_vehicles.dart';
import '../../features/home/domain/use_cases/build_trip_preview.dart';
import '../../features/trips/data/repositories/mock_trip_repository.dart';
import '../../features/trips/domain/repositories/trips_repository.dart';
import '../../features/trips/domain/use_cases/assign_driver.dart';
import '../../features/trips/domain/use_cases/can_request_extension.dart';
import '../../features/trips/domain/use_cases/cancel_trip_by_client.dart';
import '../../features/trips/domain/use_cases/cancel_trip_by_driver.dart';
import '../../features/trips/domain/use_cases/can_mark_no_show.dart';
import '../../features/trips/domain/use_cases/create_immediate_trip_request.dart';
import '../../features/trips/domain/use_cases/driver_respond_to_trip.dart';
import '../../features/trips/domain/use_cases/fetch_trips.dart';
import '../../features/trips/domain/use_cases/mark_trip_no_show.dart';
import '../../features/trips/domain/use_cases/request_trip_extension.dart';
import '../../features/trips/domain/use_cases/respond_trip_extension.dart';
import '../../features/trips/domain/use_cases/update_trip_status.dart';
import '../../features/trips/domain/use_cases/watch_driver_inbox.dart';
import '../../features/trips/domain/use_cases/watch_trip.dart';
import '../../features/profiles/data/repositories/mock_user_repository.dart';
import '../../features/profiles/domain/repositories/user_repository.dart';
import '../../features/profiles/domain/use_cases/fetch_driver_profile.dart';
import '../../features/profiles/domain/use_cases/fetch_user_profile.dart';
import '../../features/profiles/domain/use_cases/fetch_user_profiles.dart';
import '../../features/profiles/domain/use_cases/update_driver_availability.dart';
import '../../features/reservations/data/repositories/mock_reservations_repository.dart';
import '../../features/reservations/domain/repositories/reservations_repository.dart';
import '../../features/reservations/domain/use_cases/create_reservation.dart';
import '../../features/reservations/domain/use_cases/dispatch_due_reservations.dart';
import '../../features/reservations/domain/use_cases/fetch_reservations.dart';
import '../../features/reservations/domain/use_cases/run_reservation_dispatcher.dart';
import '../../features/reservations/domain/use_cases/update_reservation.dart';
import '../../features/shared/data/mock_data_store.dart';
import '../../features/tariffs/data/repositories/mock_tariff_repository.dart';
import '../../features/tariffs/domain/repositories/tariff_repository.dart';
import '../../features/tariffs/domain/use_cases/fetch_tariff_config.dart';
import '../../features/tariffs/domain/use_cases/fetch_tariff_multipliers.dart';
import '../../features/audit/data/repositories/mock_audit_repository.dart';
import '../../features/audit/domain/repositories/audit_repository.dart';
import '../../features/audit/domain/use_cases/filter_audit_log.dart';
import '../../features/audit/domain/use_cases/watch_audit_log.dart';
import '../../features/admin/data/repositories/mock_admin_repository.dart';
import '../../features/admin/domain/repositories/admin_repository.dart';
import '../../features/admin/domain/use_cases/assign_driver_to_vehicle.dart';
import '../../features/admin/domain/use_cases/build_trips_report.dart';
import '../../features/admin/domain/use_cases/fetch_dashboard_metrics.dart';
import '../../features/admin/domain/use_cases/query_trips_report.dart';
import '../../features/admin/domain/use_cases/update_client_balance.dart';
import '../../features/admin/domain/use_cases/update_tariff_config.dart';
import '../../features/admin/domain/use_cases/update_tariff_multipliers.dart';
import '../../features/location/data/datasources/device_location_data_source.dart';
import '../../features/location/data/datasources/geolocator_device_location_data_source.dart';
import '../../features/location/data/datasources/google_place_name_data_source.dart';
import '../../features/location/data/datasources/google_place_search_data_source.dart';
import '../../features/location/data/datasources/local_place_search_data_source.dart';
import '../../features/location/data/datasources/location_permission_data_source.dart';
import '../../features/location/data/repositories/device_location_repository_impl.dart';
import '../../features/location/data/repositories/in_memory_saved_locations_repository.dart';
import '../../features/location/data/repositories/location_permission_repository_impl.dart';
import '../../features/location/data/repositories/place_name_repository_impl.dart';
import '../../features/location/data/repositories/place_search_repository_impl.dart';
import '../../features/location/domain/repositories/device_location_repository.dart';
import '../../features/location/domain/repositories/location_permission_repository.dart';
import '../../features/location/domain/repositories/place_name_repository.dart';
import '../../features/location/domain/repositories/place_search_repository.dart';
import '../../features/location/domain/repositories/saved_locations_repository.dart';
import '../../core/services/connectivity_service.dart';
import '../services/connectivity_service_impl.dart';
import '../../features/location/domain/usecases/get_latest_device_location.dart';
import '../../features/location/domain/usecases/get_location_permission_status.dart';
import '../../features/location/domain/usecases/get_place_name.dart';
import '../../features/location/domain/usecases/open_location_permission_settings.dart';
import '../../features/location/domain/usecases/request_location_permission.dart';
import '../../features/location/domain/usecases/search_places.dart';
import '../../features/location/domain/usecases/watch_device_location.dart';
import '../../features/location/presentation/cubit/location_permission_cubit.dart';
import '../../features/location/presentation/cubit/place_search_cubit.dart';
import '../../features/map/data/data_sources/driver_location_data_source.dart';
import '../../features/map/data/data_sources/local_driver_location_data_source.dart';
import '../../features/map/data/data_sources/map_platform_data_source.dart';
import '../../features/map/data/data_sources/method_channel_map_platform_data_source.dart';
import '../../features/map/data/repositories/map_availability_repository_impl.dart';
import '../../features/map/data/repositories/map_repository_impl.dart';
import '../../features/map/domain/repositories/map_availability_repository.dart';
import '../../features/map/domain/repositories/map_repository.dart';
import '../../features/map/domain/use_cases/get_map_availability.dart';
import '../../features/map/domain/use_cases/load_available_drivers.dart';
import '../home/controller/home_trip_controller.dart';
import '../home/services/mock_cancellation_policy_service.dart';
import '../config/app_config.dart';
import '../config/env.dart';
import '../../core/network/http_client.dart';
import '../../core/time/clock.dart';

extension GetItInjectableX on GetIt {
  GetIt init() {
    registerLazySingleton<AppConfig>(() => const AppConfig());
    registerLazySingleton<AuthRepository>(() => FakeAuthRepository());
    final appConfig = get<AppConfig>();
    log(
      'Configuring repositories. useMockData=${appConfig.useMockData}.',
      name: 'DependencyInjection',
    );
    if (appConfig.useMockData) {
      registerLazySingleton<MockDataStore>(() => MockDataStore());
      registerLazySingleton<SessionRepository>(
        () => MockAuthRepository(get<MockDataStore>()),
      );
      registerLazySingleton<UserRepository>(
        () => MockUserRepository(get<MockDataStore>()),
      );
      registerLazySingleton<TripsRepository>(
        () => MockTripRepository(
          get<MockDataStore>(),
          get<Clock>(),
          get<TariffRepository>(),
          get<PricingRepository>(),
          get<BalanceRepository>(),
        ),
      );
      registerLazySingleton<ReservationsRepository>(
        () => MockReservationsRepository(get<MockDataStore>()),
      );
      registerLazySingleton<FleetRepository>(
        () => MockFleetRepository(get<MockDataStore>()),
      );
      registerLazySingleton<TariffRepository>(
        () => MockTariffRepository(get<MockDataStore>()),
      );
      registerLazySingleton<AuditRepository>(
        () => MockAuditRepository(get<MockDataStore>()),
      );
      registerLazySingleton<AdminRepository>(
        () => MockAdminRepository(get<MockDataStore>()),
      );
      registerLazySingleton<BalanceRepository>(
        () => MockBalanceRepository(get<MockDataStore>()),
      );
      registerLazySingleton<PricingRepository>(() => MockPricingRepository());
      registerLazySingleton<CancellationPolicyService>(
        () => const MockCancellationPolicyService(),
      );
    } else {
      log(
        'Firebase repositories are not wired. Falling back to mock data.',
        name: 'DependencyInjection',
      );
      registerLazySingleton<MockDataStore>(() => MockDataStore());
      registerLazySingleton<SessionRepository>(
        () => MockAuthRepository(get<MockDataStore>()),
      );
      registerLazySingleton<UserRepository>(
        () => MockUserRepository(get<MockDataStore>()),
      );
      registerLazySingleton<TripsRepository>(
        () => MockTripRepository(
          get<MockDataStore>(),
          get<Clock>(),
          get<TariffRepository>(),
          get<PricingRepository>(),
          get<BalanceRepository>(),
        ),
      );
      registerLazySingleton<ReservationsRepository>(
        () => MockReservationsRepository(get<MockDataStore>()),
      );
      registerLazySingleton<FleetRepository>(
        () => MockFleetRepository(get<MockDataStore>()),
      );
      registerLazySingleton<TariffRepository>(
        () => MockTariffRepository(get<MockDataStore>()),
      );
      registerLazySingleton<AuditRepository>(
        () => MockAuditRepository(get<MockDataStore>()),
      );
      registerLazySingleton<AdminRepository>(
        () => MockAdminRepository(get<MockDataStore>()),
      );
      registerLazySingleton<BalanceRepository>(
        () => MockBalanceRepository(get<MockDataStore>()),
      );
      registerLazySingleton<PricingRepository>(() => MockPricingRepository());
      registerLazySingleton<CancellationPolicyService>(
        () => const MockCancellationPolicyService(),
      );
    }
    registerLazySingleton<DeviceLocationDataSource>(
      () => GeolocatorDeviceLocationDataSource(),
    );
    registerLazySingleton<Clock>(() => SystemClock());
    registerLazySingleton<DeviceLocationRepository>(
      () => DeviceLocationRepositoryImpl(get<DeviceLocationDataSource>()),
    );
    registerLazySingleton<LocationPermissionDataSource>(
      () => LocationPermissionDataSource(),
    );
    registerLazySingleton<LocationPermissionRepository>(
      () =>
          LocationPermissionRepositoryImpl(get<LocationPermissionDataSource>()),
    );
    registerLazySingleton<DriverLocationDataSource>(
      () => LocalDriverLocationDataSource(get<MockDataStore>()),
    );
    registerLazySingleton<HttpClient>(() => HttpClient());
    registerLazySingleton<GooglePlaceNameDataSource>(
      () => GooglePlaceNameDataSource(
        httpClient: get<HttpClient>(),
        apiKey: Env.googleMapsApiKey,
      ),
    );
    registerLazySingleton<GooglePlaceSearchDataSource>(
      () => GooglePlaceSearchDataSource(
        httpClient: get<HttpClient>(),
        apiKey: Env.googleMapsApiKey,
      ),
    );
    registerLazySingleton<LocalPlaceSearchDataSource>(
      () => LocalPlaceSearchDataSource(),
    );
    registerLazySingleton<PlaceNameRepository>(
      () => PlaceNameRepositoryImpl(get<GooglePlaceNameDataSource>()),
    );
    registerLazySingleton<PlaceSearchRepository>(
      () => PlaceSearchRepositoryImpl(
        remoteDataSource: get<GooglePlaceSearchDataSource>(),
        localDataSource: get<LocalPlaceSearchDataSource>(),
      ),
    );
    registerLazySingleton<SavedLocationsRepository>(
      () => InMemorySavedLocationsRepository(),
    );
    registerLazySingleton<ConnectivityService>(() => ConnectivityServiceImpl());
    registerLazySingleton<MapPlatformDataSource>(
      () => MethodChannelMapPlatformDataSource(),
    );
    registerLazySingleton<MapAvailabilityRepository>(
      () => MapAvailabilityRepositoryImpl(get<MapPlatformDataSource>()),
    );
    registerLazySingleton<MapRepository>(
      () => MapRepositoryImpl(get<DriverLocationDataSource>()),
    );
    registerFactory<SignInUseCase>(() => SignInUseCase(get<AuthRepository>()));
    registerFactory<GetCurrentUserUseCase>(
      () => GetCurrentUserUseCase(get<AuthRepository>()),
    );
    registerFactory<SignOutUseCase>(
      () => SignOutUseCase(get<AuthRepository>()),
    );
    registerLazySingleton<DebtLimitRule>(() => const DebtLimitRule());
    registerFactory<SignInSessionUseCase>(
      () => SignInSessionUseCase(get<SessionRepository>()),
    );
    registerFactory<SignOutSessionUseCase>(
      () => SignOutSessionUseCase(get<SessionRepository>()),
    );
    registerFactory<WatchSessionUseCase>(
      () => WatchSessionUseCase(get<SessionRepository>()),
    );
    registerFactory<CreateImmediateTripRequestUseCase>(
      () => CreateImmediateTripRequestUseCase(
        get<TripsRepository>(),
        get<CanClientRequestTripUseCase>(),
      ),
    );
    registerFactory<AssignDriverUseCase>(
      () => AssignDriverUseCase(get<TripsRepository>()),
    );
    registerFactory<CanRequestExtensionUseCase>(
      () => CanRequestExtensionUseCase(get<Clock>()),
    );
    registerFactory<CanMarkNoShowUseCase>(
      () => CanMarkNoShowUseCase(get<TariffRepository>(), get<Clock>()),
    );
    registerFactory<CancelTripByClientUseCase>(
      () => CancelTripByClientUseCase(
        get<TripsRepository>(),
        get<TariffRepository>(),
        get<BalanceRepository>(),
        get<AuditRepository>(),
        get<Clock>(),
      ),
    );
    registerFactory<CancelTripByDriverUseCase>(
      () => CancelTripByDriverUseCase(
        get<TripsRepository>(),
        get<AuditRepository>(),
        get<Clock>(),
      ),
    );
    registerFactory<MarkTripNoShowUseCase>(
      () => MarkTripNoShowUseCase(
        get<TripsRepository>(),
        get<TariffRepository>(),
        get<BalanceRepository>(),
        get<AuditRepository>(),
        get<Clock>(),
      ),
    );
    registerFactory<DriverRespondToTripUseCase>(
      () => DriverRespondToTripUseCase(get<TripsRepository>()),
    );
    registerFactory<UpdateTripStatusUseCase>(
      () => UpdateTripStatusUseCase(get<TripsRepository>()),
    );
    registerFactory<RequestTripExtensionUseCase>(
      () => RequestTripExtensionUseCase(get<TripsRepository>()),
    );
    registerFactory<RespondTripExtensionUseCase>(
      () => RespondTripExtensionUseCase(get<TripsRepository>()),
    );
    registerFactory<FetchTripsUseCase>(
      () => FetchTripsUseCase(get<TripsRepository>()),
    );
    registerFactory<WatchTripUseCase>(
      () => WatchTripUseCase(get<TripsRepository>()),
    );
    registerFactory<WatchDriverInboxUseCase>(
      () => WatchDriverInboxUseCase(get<TripsRepository>()),
    );
    registerFactory<CreateReservationUseCase>(
      () =>
          CreateReservationUseCase(get<ReservationsRepository>(), get<Clock>()),
    );
    registerFactory<UpdateReservationUseCase>(
      () =>
          UpdateReservationUseCase(get<ReservationsRepository>(), get<Clock>()),
    );
    registerFactory<DispatchDueReservationsUseCase>(
      () => DispatchDueReservationsUseCase(get<ReservationsRepository>()),
    );
    registerFactory<RunReservationDispatcherUseCase>(
      () => RunReservationDispatcherUseCase(
        get<ReservationsRepository>(),
        get<TripsRepository>(),
        get<Clock>(),
      ),
    );
    registerFactory<FetchReservationsUseCase>(
      () => FetchReservationsUseCase(get<ReservationsRepository>()),
    );
    registerFactory<ComputeFareUseCase>(
      () => ComputeFareUseCase(get<PricingRepository>()),
    );
    registerFactory<BuildTripPreviewUseCase>(
      () => BuildTripPreviewUseCase(
        pricingRepository: get<PricingRepository>(),
        tariffRepository: get<TariffRepository>(),
        clock: get<Clock>(),
      ),
    );
    registerFactory<ApplyChargeUseCase>(
      () => ApplyChargeUseCase(get<BalanceRepository>()),
    );
    registerFactory<CanClientRequestTripUseCase>(
      () => CanClientRequestTripUseCase(
        get<BalanceRepository>(),
        get<DebtLimitRule>(),
      ),
    );
    registerFactory<UpdateClientBalanceUseCase>(
      () => UpdateClientBalanceUseCase(get<AdminRepository>()),
    );
    registerFactory<AssignDriverToVehicleUseCase>(
      () => AssignDriverToVehicleUseCase(
        get<AdminRepository>(),
        get<UserRepository>(),
      ),
    );
    registerFactory<UpdateTariffConfigUseCase>(
      () => UpdateTariffConfigUseCase(get<AdminRepository>()),
    );
    registerFactory<UpdateTariffMultipliersUseCase>(
      () => UpdateTariffMultipliersUseCase(get<AdminRepository>()),
    );
    registerFactory<FetchDashboardMetricsUseCase>(
      () => FetchDashboardMetricsUseCase(
        adminRepository: get<AdminRepository>(),
        userRepository: get<UserRepository>(),
      ),
    );
    registerFactory<BuildTripsReportUseCase>(
      () => BuildTripsReportUseCase(
        adminRepository: get<AdminRepository>(),
        userRepository: get<UserRepository>(),
        fleetRepository: get<FleetRepository>(),
      ),
    );
    registerFactory<QueryTripsReportUseCase>(
      () => QueryTripsReportUseCase(get<AdminRepository>()),
    );
    registerFactory<FilterAuditLogUseCase>(
      () => FilterAuditLogUseCase(get<AuditRepository>()),
    );
    registerFactory<WatchAuditLogUseCase>(
      () => WatchAuditLogUseCase(get<AuditRepository>()),
    );
    registerFactory<FetchUserProfileUseCase>(
      () => FetchUserProfileUseCase(get<UserRepository>()),
    );
    registerFactory<FetchUserProfilesUseCase>(
      () => FetchUserProfilesUseCase(get<UserRepository>()),
    );
    registerFactory<FetchDriverProfileUseCase>(
      () => FetchDriverProfileUseCase(get<UserRepository>()),
    );
    registerFactory<UpdateDriverAvailabilityUseCase>(
      () => UpdateDriverAvailabilityUseCase(get<UserRepository>()),
    );
    registerFactory<FetchFleetVehiclesUseCase>(
      () => FetchFleetVehiclesUseCase(get<FleetRepository>()),
    );
    registerFactory<FetchVehicleUseCase>(
      () => FetchVehicleUseCase(get<FleetRepository>()),
    );
    registerFactory<FetchTariffConfigUseCase>(
      () => FetchTariffConfigUseCase(get<TariffRepository>()),
    );
    registerFactory<FetchTariffMultipliersUseCase>(
      () => FetchTariffMultipliersUseCase(get<TariffRepository>()),
    );
    registerFactory<LoadAvailableDriversUseCase>(
      () => LoadAvailableDriversUseCase(get<MapRepository>()),
    );
    registerFactory<GetMapAvailabilityUseCase>(
      () => GetMapAvailabilityUseCase(get<MapAvailabilityRepository>()),
    );
    registerFactory<GetPlaceNameUseCase>(
      () => GetPlaceNameUseCase(get<PlaceNameRepository>()),
    );
    registerFactory<SearchPlacesUseCase>(
      () => SearchPlacesUseCase(get<PlaceSearchRepository>()),
    );
    registerFactory<GetLatestDeviceLocationUseCase>(
      () => GetLatestDeviceLocationUseCase(get<DeviceLocationRepository>()),
    );
    registerFactory<WatchDeviceLocationUseCase>(
      () => WatchDeviceLocationUseCase(get<DeviceLocationRepository>()),
    );
    registerFactory<GetLocationPermissionStatusUseCase>(
      () => GetLocationPermissionStatusUseCase(
        get<LocationPermissionRepository>(),
      ),
    );
    registerFactory<RequestLocationPermissionUseCase>(
      () =>
          RequestLocationPermissionUseCase(get<LocationPermissionRepository>()),
    );
    registerFactory<OpenLocationPermissionSettingsUseCase>(
      () => OpenLocationPermissionSettingsUseCase(
        get<LocationPermissionRepository>(),
      ),
    );
    registerFactory<LocationPermissionCubit>(
      () => LocationPermissionCubit(
        getStatusUseCase: get<GetLocationPermissionStatusUseCase>(),
        requestPermissionUseCase: get<RequestLocationPermissionUseCase>(),
        openSettingsUseCase: get<OpenLocationPermissionSettingsUseCase>(),
      ),
    );
    registerFactory<PlaceSearchCubit>(
      () => PlaceSearchCubit(searchPlacesUseCase: get<SearchPlacesUseCase>()),
    );
    return this;
  }
}
