import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../app/di/injection.dart';
import '../../../../app/l10n/app_localizations_ext.dart';
import '../../../../app/l10n/map_availability_messages.dart';
import '../../../../app/router/routes.dart';
import '../../../../app/theme/elevation.dart';
import '../../../../app/theme/sheet_sizes.dart';
import '../../../../app/theme/spacing.dart';
import '../../../../app/widgets/app_banner.dart';
import '../../../../app/widgets/app_card.dart';
import '../../../../app/widgets/app_list_tile.dart';
import '../../../../app/widgets/app_loading_indicator.dart';
import '../../../drivers/domain/entities/driver.dart';
import '../../../drivers/domain/entities/driver_live_location.dart';
import '../../../drivers/domain/usecases/watch_available_drivers.dart';
import '../../../drivers/domain/usecases/watch_driver_live_location.dart';
import '../../../drivers/presentation/bloc/drivers_bloc.dart';
import '../../../drivers/presentation/bloc/drivers_event.dart';
import '../../../drivers/presentation/bloc/drivers_state.dart';
import '../../../map/domain/use_cases/get_map_availability.dart';
import '../../../map/domain/use_cases/load_available_drivers.dart';
import '../../../map/presentation/bloc/map_availability_cubit.dart';
import '../../../map/presentation/bloc/map_availability_state.dart';
import '../../../map/presentation/bloc/map_bloc.dart';
import '../../../map/presentation/bloc/map_event.dart';
import '../../../map/presentation/bloc/map_state.dart';
import '../../../map/presentation/styles/map_style.dart';
import '../../../map/presentation/styles/map_visual_style.dart';
import '../../../map/presentation/widgets/map_view.dart';
import '../../domain/usecases/fetch_route_polyline.dart';
import '../cubit/route_preview_cubit.dart';
import '../cubit/route_preview_state.dart';
import 'trip_request_page.dart';

class RideOptionsArguments {
  const RideOptionsArguments({
    required this.pickup,
    required this.destination,
    required this.pickupLabel,
    required this.destinationLabel,
    required this.clientId,
    required this.clientName,
  });

  final LatLng pickup;
  final LatLng destination;
  final String pickupLabel;
  final String destinationLabel;
  final String clientId;
  final String clientName;
}

class RideOptionsPage extends StatelessWidget {
  const RideOptionsPage({
    super.key,
    required this.pickup,
    required this.destination,
    required this.pickupLabel,
    required this.destinationLabel,
    required this.clientId,
    required this.clientName,
  });

  final LatLng pickup;
  final LatLng destination;
  final String pickupLabel;
  final String destinationLabel;
  final String clientId;
  final String clientName;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => MapAvailabilityCubit(
            useCase: serviceLocator<GetMapAvailabilityUseCase>(),
          )..loadAvailability(),
        ),
        BlocProvider(
          create: (_) => MapBloc(
            loadAvailableDriversUseCase:
                serviceLocator<LoadAvailableDriversUseCase>(),
          )..add(const MapInitialized()),
        ),
        BlocProvider(
          create: (_) => RoutePreviewCubit(
            fetchRoutePolylineUseCase:
                serviceLocator<FetchRoutePolylineUseCase>(),
          )..loadRoute(pickup: pickup, destination: destination),
        ),
        BlocProvider(
          create: (_) => DriversBloc(
            watchAvailableDriversUseCase:
                serviceLocator<WatchAvailableDriversUseCase>(),
            watchDriverLiveLocationUseCase:
                serviceLocator<WatchDriverLiveLocationUseCase>(),
          )..add(const DriversStarted()),
        ),
      ],
      child: _RideOptionsView(
        pickup: pickup,
        destination: destination,
        pickupLabel: pickupLabel,
        destinationLabel: destinationLabel,
        clientId: clientId,
        clientName: clientName,
      ),
    );
  }
}

class _RideOptionsView extends StatelessWidget {
  const _RideOptionsView({
    required this.pickup,
    required this.destination,
    required this.pickupLabel,
    required this.destinationLabel,
    required this.clientId,
    required this.clientName,
  });

  final LatLng pickup;
  final LatLng destination;
  final String pickupLabel;
  final String destinationLabel;
  final String clientId;
  final String clientName;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final mapPaddingBottom =
                  constraints.maxHeight * AppSheetSizes.peek;
              return _RideOptionsMap(
                pickup: pickup,
                destination: destination,
                pickupLabel: pickupLabel,
                destinationLabel: destinationLabel,
                padding: EdgeInsets.only(bottom: mapPaddingBottom),
              );
            },
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Align(
                alignment: Alignment.topLeft,
                child: Material(
                  color: Theme.of(context).colorScheme.surface,
                  shape: const CircleBorder(),
                  elevation: AppElevation.card,
                  child: IconButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.arrow_back),
                    tooltip: context.l10n.backAction,
                  ),
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: _AvailableDriversSheet(
              clientId: clientId,
              clientName: clientName,
              destinationLabel: destinationLabel,
            ),
          ),
        ],
      ),
    );
  }
}

class _RideOptionsMap extends StatelessWidget {
  const _RideOptionsMap({
    required this.pickup,
    required this.destination,
    required this.pickupLabel,
    required this.destinationLabel,
    required this.padding,
  });

  final LatLng pickup;
  final LatLng destination;
  final String pickupLabel;
  final String destinationLabel;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MapAvailabilityCubit, MapAvailabilityState>(
      builder: (context, availabilityState) {
        if (availabilityState.status == MapAvailabilityStatus.loading) {
          return const Center(child: AppLoadingIndicator());
        }

        if (availabilityState.status == MapAvailabilityStatus.unavailable) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: AppBanner(
                title: context.l10n.mapUnavailableTitle,
                message: mapAvailabilityMessage(
                  context,
                  availabilityState.reason,
                ),
                variant: AppBannerVariant.warning,
              ),
            ),
          );
        }

        return BlocBuilder<MapBloc, MapState>(
          builder: (context, mapState) {
            return BlocBuilder<RoutePreviewCubit, RoutePreviewState>(
              builder: (context, routeState) {
                return MapView(
                  markers: _buildMarkers(mapState),
                  polylines: _buildPolylines(context, routeState),
                  cameraPosition: _cameraPosition(),
                  onCameraMove: (position) => context
                      .read<MapBloc>()
                      .add(MapCameraUpdated(zoom: position.zoom)),
                  mapStyle: MapStyle.premium,
                  padding: padding,
                  disabledPlaceholder: Center(
                    child: Text(context.l10n.mapDisabledMessage),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  CameraPosition _cameraPosition() {
    final midpoint = LatLng(
      (pickup.latitude + destination.latitude) / 2,
      (pickup.longitude + destination.longitude) / 2,
    );
    return CameraPosition(target: midpoint, zoom: 13.5);
  }

  Set<Marker> _buildMarkers(MapState mapState) {
    final markers = Set<Marker>.of(mapState.markers);
    markers
      ..add(
        MapVisualStyle.pickupMarker(
          position: pickup,
          label: pickupLabel,
        ),
      )
      ..add(
        MapVisualStyle.destinationMarker(
          position: destination,
          label: destinationLabel,
        ),
      );
    return markers;
  }

  Set<Polyline> _buildPolylines(
    BuildContext context,
    RoutePreviewState routeState,
  ) {
    if (routeState.status != RoutePreviewStatus.success ||
        routeState.polyline.isEmpty) {
      return {};
    }

    return {
      MapVisualStyle.routePolyline(
        context: context,
        points: routeState.polyline,
      ),
    };
  }
}

class _AvailableDriversSheet extends StatelessWidget {
  const _AvailableDriversSheet({
    required this.clientId,
    required this.clientName,
    required this.destinationLabel,
  });

  final String clientId;
  final String clientName;
  final String destinationLabel;

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: AppSheetSizes.peek,
      minChildSize: AppSheetSizes.peek,
      maxChildSize: AppSheetSizes.full,
      snap: true,
      snapSizes: const [AppSheetSizes.peek, AppSheetSizes.full],
      builder: (context, controller) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: AppCard(
            padding: EdgeInsets.zero,
            margin: EdgeInsets.zero,
            child: ListView(
              controller: controller,
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                Text(
                  context.l10n.availableDriversTitle,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpacing.md),
                BlocBuilder<DriversBloc, DriversState>(
                  builder: (context, state) {
                    if (state.status == DriversStatus.loading ||
                        state.status == DriversStatus.initial) {
                      return const Center(child: AppLoadingIndicator());
                    }

                    if (state.status == DriversStatus.failure) {
                      return Text(context.l10n.driverAvailabilityLoadFailed);
                    }

                    return _DriverList(
                      drivers: state.drivers,
                      liveLocations: state.liveLocations,
                      clientId: clientId,
                      clientName: clientName,
                      destinationLabel: destinationLabel,
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _DriverList extends StatelessWidget {
  const _DriverList({
    required this.drivers,
    required this.liveLocations,
    required this.clientId,
    required this.clientName,
    required this.destinationLabel,
  });

  final List<Driver> drivers;
  final Map<String, DriverLiveLocation> liveLocations;
  final String clientId;
  final String clientName;
  final String destinationLabel;

  @override
  Widget build(BuildContext context) {
    if (drivers.isEmpty) {
      return Text(context.l10n.noDriversAvailable);
    }

    return Column(
      children: List.generate(drivers.length, (index) {
        final driver = drivers[index];
        final isLast = index == drivers.length - 1;
        return Column(
          children: [
            AppListTile(
              title: driver.name,
              subtitle: driver.isAvailable
                  ? context.l10n.driverStatusOnline
                  : context.l10n.driverStatusOffline,
              leading: CircleAvatar(
                backgroundColor: driver.isAvailable
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).colorScheme.outline,
                child: Text(driver.name.substring(0, 1)),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                debugPrint(
                  'RideOptionsPage: selected ${driver.id}, '
                  'navigating to trip request.',
                );
                Navigator.of(context).pushNamed(
                  AppRoutes.trip,
                  arguments: TripRequestArguments(
                    clientId: clientId,
                    clientName: clientName,
                    driver: driver,
                    driverLocation: liveLocations[driver.id],
                    destinationLabel: destinationLabel,
                  ),
                );
              },
            ),
            if (!isLast) const Divider(height: 1),
          ],
        );
      }),
    );
  }
}
