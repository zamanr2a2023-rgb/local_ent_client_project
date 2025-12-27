import 'package:get_it/get_it.dart';

import '../../features/auth/data/repositories/fake_auth_repository.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/use_cases/get_current_user.dart';
import '../../features/auth/domain/use_cases/sign_in.dart';
import '../../features/auth/domain/use_cases/sign_out.dart';
import '../../features/chat/data/repositories/chat_repository_fake_impl.dart';
import '../../features/chat/domain/repositories/chat_repository.dart';
import '../../features/chat/domain/usecases/send_message.dart';
import '../../features/chat/domain/usecases/watch_messages.dart';
import '../../features/drivers/data/datasources/drivers_fake_datasource.dart';
import '../../features/drivers/data/repositories/drivers_repository_fake_impl.dart';
import '../../features/drivers/domain/repositories/drivers_repository.dart';
import '../../features/drivers/domain/usecases/set_driver_availability.dart';
import '../../features/drivers/domain/usecases/watch_available_drivers.dart';
import '../../features/drivers/domain/usecases/watch_driver_live_location.dart';
import '../../features/drivers/presentation/bloc/drivers_bloc.dart';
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
import '../../features/trips/data/datasources/google_routing_datasource.dart';
import '../../features/trips/data/datasources/local_destination_suggestions_data_source.dart';
import '../../features/trips/data/datasources/local_ride_options_data_source.dart';
import '../../features/trips/data/datasources/trip_share_data_source.dart';
import '../../features/trips/data/repositories/destination_suggestions_repository_fake_impl.dart';
import '../../features/trips/data/repositories/ride_options_repository_fake_impl.dart';
import '../../features/trips/data/repositories/trip_share_repository_impl.dart';
import '../../features/trips/data/repositories/trip_payment_repository_fake_impl.dart';
import '../../features/trips/data/repositories/trip_rating_repository_fake_impl.dart';
import '../../features/trips/data/repositories/trips_repository_fake_impl.dart';
import '../../features/trips/domain/repositories/trips_repository.dart';
import '../../features/trips/domain/repositories/destination_suggestions_repository.dart';
import '../../features/trips/domain/repositories/trip_payment_repository.dart';
import '../../features/trips/domain/repositories/trip_rating_repository.dart';
import '../../features/trips/domain/repositories/ride_options_repository.dart';
import '../../features/trips/domain/repositories/trip_share_repository.dart';
import '../../features/trips/domain/usecases/estimate_fare.dart';
import '../../features/trips/domain/usecases/fetch_payment_details.dart';
import '../../features/trips/domain/usecases/fetch_route_polyline.dart';
import '../../features/trips/domain/usecases/get_destination_suggestions.dart';
import '../../features/trips/domain/usecases/get_ride_options.dart';
import '../../features/trips/domain/usecases/request_trip.dart';
import '../../features/trips/domain/usecases/select_payment_method.dart';
import '../../features/trips/domain/usecases/share_trip_eta.dart';
import '../../features/trips/domain/usecases/submit_trip_rating.dart';
import '../../features/trips/domain/usecases/update_trip_status.dart';
import '../../features/trips/domain/usecases/watch_driver_trip.dart';
import '../../features/trips/domain/usecases/watch_driver_requests.dart';
import '../../features/trips/domain/usecases/watch_trip.dart';
import '../../features/trips/presentation/cubit/destination_suggestions_cubit.dart';
import '../../features/trips/presentation/cubit/ride_options_cubit.dart';
import '../../features/trips/presentation/cubit/route_preview_cubit.dart';
import '../config/env.dart';
import '../../core/network/http_client.dart';

extension GetItInjectableX on GetIt {
  GetIt init() {
    registerLazySingleton<AuthRepository>(() => FakeAuthRepository());
    registerLazySingleton<ChatRepository>(() => ChatRepositoryFakeImpl());
    registerLazySingleton<DriversFakeDataSource>(() => DriversFakeDataSource());
    registerLazySingleton<DriversRepository>(
      () => DriversRepositoryFakeImpl(get<DriversFakeDataSource>()),
    );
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
    registerLazySingleton<GoogleRoutingDataSource>(
      () => GoogleRoutingDataSource(
        httpClient: get<HttpClient>(),
        apiKey: Env.googleMapsApiKey,
      ),
    );
    registerLazySingleton<LocalDestinationSuggestionsDataSource>(
      () => LocalDestinationSuggestionsDataSource(),
    );
    registerLazySingleton<LocalRideOptionsDataSource>(
      () => LocalRideOptionsDataSource(),
    );
    registerLazySingleton<TripShareDataSource>(() => TripShareDataSource());
    registerLazySingleton<MapPlatformDataSource>(
      () => MethodChannelMapPlatformDataSource(),
    );
    registerLazySingleton<MapAvailabilityRepository>(
      () => MapAvailabilityRepositoryImpl(get<MapPlatformDataSource>()),
    );
    registerLazySingleton<MapRepository>(
      () => MapRepositoryImpl(get<DriverLocationDataSource>()),
    );
    registerLazySingleton<TripsRepository>(
      () => TripsRepositoryFakeImpl(get<GoogleRoutingDataSource>()),
    );
    registerLazySingleton<DestinationSuggestionsRepository>(
      () => DestinationSuggestionsRepositoryFakeImpl(
        get<LocalDestinationSuggestionsDataSource>(),
      ),
    );
    registerLazySingleton<RideOptionsRepository>(
      () => RideOptionsRepositoryFakeImpl(get<LocalRideOptionsDataSource>()),
    );
    registerLazySingleton<TripShareRepository>(
      () => TripShareRepositoryImpl(get<TripShareDataSource>()),
    );
    registerLazySingleton<TripPaymentRepository>(
      () => TripPaymentRepositoryFakeImpl(),
    );
    registerLazySingleton<TripRatingRepository>(
      () => TripRatingRepositoryFakeImpl(),
    );
    registerFactory<SignInUseCase>(() => SignInUseCase(get<AuthRepository>()));
    registerFactory<GetCurrentUserUseCase>(
      () => GetCurrentUserUseCase(get<AuthRepository>()),
    );
    registerFactory<SignOutUseCase>(
      () => SignOutUseCase(get<AuthRepository>()),
    );
    registerFactory<WatchMessagesUseCase>(
      () => WatchMessagesUseCase(get<ChatRepository>()),
    );
    registerFactory<SendMessageUseCase>(
      () => SendMessageUseCase(get<ChatRepository>()),
    );
    registerFactory<LoadAvailableDriversUseCase>(
      () => LoadAvailableDriversUseCase(get<MapRepository>()),
    );
    registerFactory<WatchAvailableDriversUseCase>(
      () => WatchAvailableDriversUseCase(get<DriversRepository>()),
    );
    registerFactory<WatchDriverLiveLocationUseCase>(
      () => WatchDriverLiveLocationUseCase(get<DriversRepository>()),
    );
    registerFactory<SetDriverAvailabilityUseCase>(
      () => SetDriverAvailabilityUseCase(get<DriversRepository>()),
    );
    registerFactory<EstimateFareUseCase>(
      () => EstimateFareUseCase(get<TripsRepository>()),
    );
    registerFactory<FetchPaymentDetailsUseCase>(
      () => FetchPaymentDetailsUseCase(get<TripPaymentRepository>()),
    );
    registerFactory<GetDestinationSuggestionsUseCase>(
      () => GetDestinationSuggestionsUseCase(
        get<DestinationSuggestionsRepository>(),
      ),
    );
    registerFactory<GetRideOptionsUseCase>(
      () => GetRideOptionsUseCase(get<RideOptionsRepository>()),
    );
    registerFactory<RequestTripUseCase>(
      () => RequestTripUseCase(get<TripsRepository>()),
    );
    registerFactory<SelectPaymentMethodUseCase>(
      () => SelectPaymentMethodUseCase(get<TripPaymentRepository>()),
    );
    registerFactory<ShareTripEtaUseCase>(
      () => ShareTripEtaUseCase(get<TripShareRepository>()),
    );
    registerFactory<SubmitTripRatingUseCase>(
      () => SubmitTripRatingUseCase(get<TripRatingRepository>()),
    );
    registerFactory<WatchTripUseCase>(
      () => WatchTripUseCase(get<TripsRepository>()),
    );
    registerFactory<WatchDriverTripUseCase>(
      () => WatchDriverTripUseCase(get<TripsRepository>()),
    );
    registerFactory<WatchDriverRequestsUseCase>(
      () => WatchDriverRequestsUseCase(get<TripsRepository>()),
    );
    registerFactory<UpdateTripStatusUseCase>(
      () => UpdateTripStatusUseCase(get<TripsRepository>()),
    );
    registerFactory<FetchRoutePolylineUseCase>(
      () => FetchRoutePolylineUseCase(get<TripsRepository>()),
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
    registerFactory<DestinationSuggestionsCubit>(
      () => DestinationSuggestionsCubit(
        getDestinationSuggestionsUseCase: get<GetDestinationSuggestionsUseCase>(),
      ),
    );
    registerFactory<DriversBloc>(
      () => DriversBloc(
        watchAvailableDriversUseCase: get<WatchAvailableDriversUseCase>(),
        watchDriverLiveLocationUseCase: get<WatchDriverLiveLocationUseCase>(),
      ),
    );
    registerFactory<RideOptionsCubit>(
      () => RideOptionsCubit(
        getRideOptionsUseCase: get<GetRideOptionsUseCase>(),
      ),
    );
    registerFactory<RoutePreviewCubit>(
      () => RoutePreviewCubit(
        fetchRoutePolylineUseCase: get<FetchRoutePolylineUseCase>(),
      ),
    );
    return this;
  }
}
