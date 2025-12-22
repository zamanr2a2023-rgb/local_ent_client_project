import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injection.dart';
import '../../../../app/theme/spacing.dart';
import '../../../../app/widgets/app_card.dart';
import '../../../../app/widgets/app_list_tile.dart';
import '../../../map/domain/entities/driver_location.dart';
import '../../../map/domain/use_cases/load_available_drivers.dart';
import '../../../map/presentation/bloc/map_bloc.dart';
import '../../../map/presentation/bloc/map_availability_cubit.dart';
import '../../../map/presentation/bloc/map_availability_state.dart';
import '../../../map/presentation/bloc/map_event.dart';
import '../../../map/presentation/bloc/map_state.dart';
import '../../../map/presentation/widgets/map_view.dart';
import '../../../map/domain/use_cases/get_map_availability.dart';

class ClientHomeScreen extends StatelessWidget {
  const ClientHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => MapBloc(
            loadAvailableDriversUseCase:
                serviceLocator<LoadAvailableDriversUseCase>(),
          )..add(const MapInitialized()),
        ),
        BlocProvider(
          create: (_) => MapAvailabilityCubit(
            useCase: serviceLocator<GetMapAvailabilityUseCase>(),
          )..loadAvailability(),
        ),
      ],
      child: const _ClientHomeView(),
    );
  }
}

class _ClientHomeView extends StatelessWidget {
  const _ClientHomeView();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Available drivers',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: AppSpacing.md),
          Expanded(
            child: AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  Expanded(
                    flex: 3,
                    child: BlocBuilder<MapAvailabilityCubit,
                        MapAvailabilityState>(
                      builder: (context, availabilityState) {
                        switch (availabilityState.status) {
                          case MapAvailabilityStatus.loading:
                            return const Center(
                              child: CircularProgressIndicator(),
                            );
                          case MapAvailabilityStatus.available:
                            return BlocBuilder<MapBloc, MapState>(
                              builder: (context, state) {
                                return MapView(
                                  markers: state.markers,
                                  cameraPosition: state.cameraPosition,
                                  onCameraMove: (position) => context
                                      .read<MapBloc>()
                                      .add(MapCameraUpdated(
                                        zoom: position.zoom,
                                      )),
                                );
                              },
                            );
                          case MapAvailabilityStatus.unavailable:
                            return _MapUnavailableMessage(
                              message: availabilityState.message ??
                                  'Google Maps is unavailable.',
                            );
                        }
                      },
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: BlocBuilder<MapBloc, MapState>(
                      builder: (context, state) {
                        if (state.status == MapStatus.loading) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }

                        if (state.status == MapStatus.failure) {
                          return Center(
                            child: Text(
                              state.errorMessage ??
                                  'Unable to load driver availability.',
                            ),
                          );
                        }

                        return _DriverList(drivers: state.drivers);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DriverList extends StatelessWidget {
  const _DriverList({required this.drivers});

  final List<DriverLocation> drivers;

  @override
  Widget build(BuildContext context) {
    if (drivers.isEmpty) {
      return const Center(
        child: Text('No drivers are currently available.'),
      );
    }

    return ListView.separated(
      itemCount: drivers.length,
      separatorBuilder: (_, index) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final driver = drivers[index];
        return AppListTile(
          title: driver.name,
          subtitle: driver.isOnline ? 'Online' : 'Offline',
          leading: CircleAvatar(
            backgroundColor: driver.isOnline
                ? Theme.of(context).colorScheme.primary
                : Theme.of(context).colorScheme.outline,
            child: Text(driver.name.substring(0, 1)),
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: () {
            debugPrint('ClientHomeScreen: selected ${driver.id}.');
          },
        );
      },
    );
  }
}

class _MapUnavailableMessage extends StatelessWidget {
  const _MapUnavailableMessage({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Text(
          message,
          style: Theme.of(context).textTheme.bodyMedium,
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
