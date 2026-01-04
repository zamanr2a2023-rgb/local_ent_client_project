import 'package:get_it/get_it.dart';

import '../../features/auth/data/repositories/fake_auth_repository.dart';
import '../../features/auth/data/repositories/mock_auth_repository.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/repositories/session_repository.dart';
import '../../features/auth/domain/use_cases/get_current_user.dart';
import '../../features/auth/domain/use_cases/sign_in.dart';
import '../../features/auth/domain/use_cases/sign_out.dart';
import '../../features/billing/data/repositories/mock_balance_repository.dart';
import '../../features/billing/data/repositories/mock_pricing_repository.dart';
import '../../features/billing/domain/repositories/balance_repository.dart';
import '../../features/billing/domain/repositories/pricing_repository.dart';
import '../../features/trips/data/repositories/mock_trip_repository.dart';
import '../../features/trips/domain/repositories/trips_repository.dart';
import '../../features/profiles/data/repositories/mock_user_repository.dart';
import '../../features/profiles/domain/repositories/user_repository.dart';
import '../../features/shared/data/mock_data_store.dart';
import '../../features/tariffs/data/repositories/mock_tariff_repository.dart';
import '../../features/tariffs/domain/repositories/tariff_repository.dart';
import '../../features/audit/data/repositories/mock_audit_repository.dart';
import '../../features/audit/domain/repositories/audit_repository.dart';
import '../../features/admin/data/repositories/mock_admin_repository.dart';
import '../../features/admin/domain/repositories/admin_repository.dart';
import '../../features/location/data/datasources/device_location_data_source.dart';
import '../../features/location/data/datasources/geolocator_device_location_data_source.dart';
import '../../features/location/data/datasources/google_place_name_data_source.dart';
import '../../features/location/data/datasources/google_place_search_data_source.dart';
import '../../features/location/data/datasources/local_place_search_data_source.dart';
import '../../features/location/data/datasources/location_permission_data_source.dart';
import '../../features/location/data/repositories/device_location_repository_impl.dart';
import '../../features/location/data/repositories/location_permission_repository_impl.dart';
import '../../features/location/data/repositories/place_name_repository_impl.dart';
import '../../features/location/data/repositories/place_search_repository_impl.dart';
import '../../features/location/domain/repositories/device_location_repository.dart';
import '../../features/location/domain/repositories/location_permission_repository.dart';
import '../../features/location/domain/repositories/place_name_repository.dart';
import '../../features/location/domain/repositories/place_search_repository.dart';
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
import '../config/env.dart';
import '../../core/network/http_client.dart';

extension GetItInjectableX on GetIt {
  GetIt init() {
    registerLazySingleton<AuthRepository>(() => FakeAuthRepository());
    registerLazySingleton<MockDataStore>(() => MockDataStore());
    registerLazySingleton<SessionRepository>(
      () => MockAuthRepository(get<MockDataStore>()),
    );
    registerLazySingleton<UserRepository>(
      () => MockUserRepository(get<MockDataStore>()),
    );
    registerLazySingleton<TripsRepository>(
      () => MockTripRepository(get<MockDataStore>()),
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
    registerLazySingleton<DeviceLocationDataSource>(
      () => GeolocatorDeviceLocationDataSource(),
    );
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
      () => LocalDriverLocationDataSource(),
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
