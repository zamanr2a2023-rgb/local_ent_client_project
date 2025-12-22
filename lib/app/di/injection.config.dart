import 'package:get_it/get_it.dart';

import '../../features/auth/data/repositories/fake_auth_repository.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/use_cases/sign_in.dart';
import '../../features/auth/domain/use_cases/sign_out.dart';
import '../../features/drivers/data/datasources/drivers_fake_datasource.dart';
import '../../features/drivers/data/repositories/drivers_repository_fake_impl.dart';
import '../../features/drivers/domain/repositories/drivers_repository.dart';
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

extension GetItInjectableX on GetIt {
  GetIt init() {
    registerLazySingleton<AuthRepository>(() => FakeAuthRepository());
    registerLazySingleton<DriversFakeDataSource>(() => DriversFakeDataSource());
    registerLazySingleton<DriversRepository>(
      () => DriversRepositoryFakeImpl(get<DriversFakeDataSource>()),
    );
    registerLazySingleton<DriverLocationDataSource>(
      () => LocalDriverLocationDataSource(),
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
    registerFactory<SignInUseCase>(
      () => SignInUseCase(get<AuthRepository>()),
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
    return this;
  }
}
