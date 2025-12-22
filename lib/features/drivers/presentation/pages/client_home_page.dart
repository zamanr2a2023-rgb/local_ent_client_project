import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../app/di/injection.dart';
import '../../../../app/theme/spacing.dart';
import '../../../../app/widgets/app_banner.dart';
import '../../../../app/widgets/app_button.dart';
import '../../../../app/widgets/app_card.dart';
import '../../../../app/widgets/app_list_tile.dart';
import '../../../../app/widgets/app_loading_indicator.dart';
import '../../../auth/domain/use_cases/get_current_user.dart';
import '../../../location/presentation/cubit/location_permission_cubit.dart';
import '../../../location/presentation/cubit/location_permission_state.dart';
import '../../../map/domain/use_cases/get_map_availability.dart';
import '../../../map/presentation/bloc/map_availability_cubit.dart';
import '../../../map/presentation/bloc/map_availability_state.dart';
import '../../../map/presentation/widgets/map_view.dart';
import '../../../trips/presentation/pages/trip_request_page.dart';
import '../bloc/drivers_bloc.dart';
import '../bloc/drivers_event.dart';
import '../bloc/drivers_state.dart';

class ClientHomePage extends StatefulWidget {
  const ClientHomePage({super.key});

  @override
  State<ClientHomePage> createState() => _ClientHomePageState();
}

class _ClientHomePageState extends State<ClientHomePage> {
  late final String _clientId;
  late final String _clientName;

  @override
  void initState() {
    super.initState();
    final account = serviceLocator<GetCurrentUserUseCase>().execute();
    _clientId = account?.id ??
        'client-session-${DateTime.now().millisecondsSinceEpoch}';
    _clientName = account?.name ?? 'Client';
    if (account == null) {
      debugPrint(
        'ClientHomePage: no authenticated user, using session id $_clientId.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => serviceLocator<DriversBloc>()
            ..add(const DriversStarted()),
        ),
        BlocProvider(
          create: (_) => MapAvailabilityCubit(
            useCase: serviceLocator<GetMapAvailabilityUseCase>(),
          )..loadAvailability(),
        ),
        BlocProvider(
          create: (_) => serviceLocator<LocationPermissionCubit>()
            ..initialize(),
        ),
      ],
      child: _ClientHomeView(
        clientId: _clientId,
        clientName: _clientName,
      ),
    );
  }
}

class _ClientHomeView extends StatelessWidget {
  const _ClientHomeView({
    required this.clientId,
    required this.clientName,
  });

  final String clientId;
  final String clientName;

  static const CameraPosition _initialCameraPosition = CameraPosition(
    target: LatLng(37.7749, -122.4194),
    zoom: 12.5,
  );

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        BlocBuilder<LocationPermissionCubit, LocationPermissionState>(
          builder: (context, permissionState) {
            return BlocBuilder<MapAvailabilityCubit, MapAvailabilityState>(
              builder: (context, availabilityState) {
                if (availabilityState.status ==
                    MapAvailabilityStatus.loading) {
                  return const Center(child: AppLoadingIndicator());
                }

                if (availabilityState.status ==
                    MapAvailabilityStatus.unavailable) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: AppBanner(
                        title: 'Map unavailable',
                        message: availabilityState.message ??
                            'Google Maps is unavailable right now.',
                        variant: AppBannerVariant.warning,
                      ),
                    ),
                  );
                }

                return BlocBuilder<DriversBloc, DriversState>(
                  builder: (context, driversState) {
                    final markers = _buildMarkers(
                      context,
                      driversState,
                    );
                    final myLocationEnabled =
                        permissionState.status ==
                            LocationPermissionStatusType.granted;

                    return MapView(
                      markers: markers,
                      cameraPosition: _initialCameraPosition,
                      myLocationEnabled: myLocationEnabled,
                      onCameraMove: (_) {},
                    );
                  },
                );
              },
            );
          },
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: BlocBuilder<LocationPermissionCubit,
                LocationPermissionState>(
              builder: (context, permissionState) {
                final banner = _buildPermissionBanner(
                  context,
                  permissionState,
                );
                if (banner == null) {
                  return const SizedBox.shrink();
                }
                return Align(
                  alignment: Alignment.topCenter,
                  child: banner,
                );
              },
            ),
          ),
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: _DriversBottomSheet(
            clientId: clientId,
            clientName: clientName,
          ),
        ),
      ],
    );
  }

  Set<Marker> _buildMarkers(BuildContext context, DriversState state) {
    final selectedDriverId = state.selectedDriverId;
    return state.drivers
        .map(
          (driver) {
            final location = state.liveLocations[driver.id];
            if (location == null) {
              return null;
            }
            final isSelected = driver.id == selectedDriverId;
            final hue = isSelected
                ? BitmapDescriptor.hueAzure
                : BitmapDescriptor.hueRed;
            return Marker(
              markerId: MarkerId(driver.id),
              position: LatLng(location.latitude, location.longitude),
              icon: BitmapDescriptor.defaultMarkerWithHue(hue),
              infoWindow: InfoWindow(
                title: driver.name,
                snippet: '${driver.vehicleModel} • ${driver.vehiclePlate}',
              ),
              onTap: () {
                context.read<DriversBloc>().add(DriverSelected(driver.id));
              },
            );
          },
        )
        .whereType<Marker>()
        .toSet();
  }

  Widget? _buildPermissionBanner(
    BuildContext context,
    LocationPermissionState state,
  ) {
    switch (state.status) {
      case LocationPermissionStatusType.denied:
        return AppBanner(
          title: 'Location access needed',
          message: state.message ??
              'Enable location to show your position on the map.',
          variant: AppBannerVariant.warning,
          action: AppButton(
            label: 'Allow',
            variant: AppButtonVariant.secondary,
            onPressed: () =>
                context.read<LocationPermissionCubit>().requestPermission(),
          ),
        );
      case LocationPermissionStatusType.permanentlyDenied:
        return AppBanner(
          title: 'Location blocked',
          message: state.message ??
              'Open settings to allow location for Local Transport.',
          variant: AppBannerVariant.error,
          action: AppButton(
            label: 'Open settings',
            variant: AppButtonVariant.secondary,
            onPressed: () =>
                context.read<LocationPermissionCubit>().openSettings(),
          ),
        );
      case LocationPermissionStatusType.failure:
        return AppBanner(
          title: 'Location unavailable',
          message: state.message ??
              'We could not confirm your location permission.',
          variant: AppBannerVariant.error,
        );
      case LocationPermissionStatusType.requesting:
      case LocationPermissionStatusType.granted:
      case LocationPermissionStatusType.initial:
        return null;
    }
  }
}

class _DriversBottomSheet extends StatelessWidget {
  const _DriversBottomSheet({
    required this.clientId,
    required this.clientName,
  });

  final String clientId;
  final String clientName;

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.28,
      minChildSize: 0.2,
      maxChildSize: 0.6,
      builder: (context, controller) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Available drivers',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const Icon(Icons.keyboard_arrow_up),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: BlocBuilder<DriversBloc, DriversState>(
                    builder: (context, state) {
                      if (state.status == DriversStatus.loading ||
                          state.status == DriversStatus.initial) {
                        return const Center(child: AppLoadingIndicator());
                      }

                      if (state.status == DriversStatus.failure) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.all(AppSpacing.lg),
                            child: AppBanner(
                              title: 'Drivers unavailable',
                              message: state.errorMessage ??
                                  'Unable to load drivers right now.',
                              variant: AppBannerVariant.error,
                            ),
                          ),
                        );
                      }

                      if (state.drivers.isEmpty) {
                        return const Center(
                          child: Text(
                            'No available drivers at the moment.',
                          ),
                        );
                      }

                      return ListView.separated(
                        controller: controller,
                        itemCount: state.drivers.length,
                        separatorBuilder: (_, index) =>
                            const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final driver = state.drivers[index];
                          final isSelected =
                              driver.id == state.selectedDriverId;
                          return AppListTile(
                            title: driver.name,
                            subtitle:
                                '${driver.vehicleModel} • ${driver.vehiclePlate}',
                            leading: CircleAvatar(
                              backgroundColor: isSelected
                                  ? Theme.of(context).colorScheme.primary
                                  : Theme.of(context).colorScheme.surfaceTint,
                              child: Text(driver.name.substring(0, 1)),
                            ),
                            trailing: Icon(
                              isSelected
                                  ? Icons.check_circle
                                  : Icons.radio_button_unchecked,
                              color: isSelected
                                  ? Theme.of(context).colorScheme.primary
                                  : Theme.of(context)
                                      .colorScheme
                                      .outlineVariant,
                            ),
                            onTap: () => context
                                .read<DriversBloc>()
                                .add(DriverSelected(driver.id)),
                          );
                        },
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: BlocBuilder<DriversBloc, DriversState>(
                    builder: (context, state) {
                      final selectedDriverId = state.selectedDriverId;
                      final selectedDriver = selectedDriverId == null
                          ? null
                          : state.drivers.firstWhere(
                              (driver) => driver.id == selectedDriverId,
                            );
                      final selectedLocation = selectedDriverId == null
                          ? null
                          : state.liveLocations[selectedDriverId];

                      return AppButton(
                        label: 'Request trip',
                        isFullWidth: true,
                        onPressed: selectedDriver == null
                            ? null
                            : () {
                                debugPrint(
                                  'ClientHomePage: requesting trip for '
                                  'driverId=${selectedDriver.id}.',
                                );
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => TripRequestPage(
                                      clientId: clientId,
                                      clientName: clientName,
                                      driver: selectedDriver,
                                      driverLocation: selectedLocation,
                                    ),
                                  ),
                                );
                              },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
