import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../app/di/injection.dart';
import '../../../../app/l10n/app_localizations_ext.dart';
import '../../../../app/l10n/map_availability_messages.dart';
import '../../../../app/router/app_router.dart';
import '../../../../app/router/routes.dart';
import '../../../../app/theme/sheet_sizes.dart';
import '../../../../app/theme/spacing.dart';
import '../../../../app/widgets/app_banner.dart';
import '../../../../app/widgets/app_account_sheet.dart';
import '../../../../app/widgets/app_button.dart';
import '../../../../app/widgets/app_card.dart';
import '../../../../app/widgets/app_list_tile.dart';
import '../../../../app/widgets/app_loading_indicator.dart';
import '../../../../app/widgets/app_text_field.dart';
import '../../../auth/domain/use_cases/get_current_user.dart';
import '../../../auth/domain/use_cases/sign_out.dart';
import '../../../location/presentation/cubit/location_permission_cubit.dart';
import '../../../location/presentation/cubit/location_permission_failure_reason.dart';
import '../../../location/presentation/cubit/location_permission_state.dart';
import '../../../map/domain/use_cases/get_map_availability.dart';
import '../../../map/presentation/bloc/map_availability_cubit.dart';
import '../../../map/presentation/bloc/map_availability_state.dart';
import '../../../map/presentation/styles/map_style.dart';
import '../../../map/presentation/styles/map_visual_style.dart';
import '../../../map/presentation/widgets/map_view.dart';
import '../../../trips/presentation/pages/trip_request_page.dart';
import '../bloc/drivers_bloc.dart';
import '../bloc/drivers_event.dart';
import '../bloc/drivers_failure_reason.dart';
import '../bloc/drivers_state.dart';

class ClientHomePage extends StatefulWidget {
  const ClientHomePage({super.key});

  @override
  State<ClientHomePage> createState() => _ClientHomePageState();
}

class _ClientHomePageState extends State<ClientHomePage> {
  late final String _clientId;
  String? _clientName;
  bool _didSetDefaultName = false;

  @override
  void initState() {
    super.initState();
    final account = serviceLocator<GetCurrentUserUseCase>().execute();
    _clientId = account?.id ??
        'client-session-${DateTime.now().millisecondsSinceEpoch}';
    _clientName = account?.name;
    if (account == null) {
      debugPrint(
        'ClientHomePage: no authenticated user, using session id $_clientId.',
      );
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_clientName == null && !_didSetDefaultName) {
      _clientName = context.l10n.defaultClientName;
      _didSetDefaultName = true;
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
        clientName: _clientName ?? context.l10n.defaultClientName,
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
                      mapStyle: MapStyle.premium,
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
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _ClientHeaderCard(
                      clientName: clientName,
                      onProfileTap: () => _openAccountSheet(
                        context,
                        clientName,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    if (_buildPermissionBanner(context, permissionState)
                        case final banner?)
                      banner,
                  ],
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
            return MapVisualStyle.driverMarker(
              id: driver.id,
              position: LatLng(location.latitude, location.longitude),
              label: driver.name,
              snippet: '${driver.vehicleModel} • ${driver.vehiclePlate}',
              isHighlighted: isSelected,
              onTap: () {
                _selectDriver(context, driver.id);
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
          title: context.l10n.locationAccessNeededTitle,
          message: context.l10n.locationAccessNeededMessage,
          variant: AppBannerVariant.warning,
          action: AppButton(
            label: context.l10n.allowAction,
            variant: AppButtonVariant.secondary,
            onPressed: () =>
                context.read<LocationPermissionCubit>().requestPermission(),
          ),
        );
      case LocationPermissionStatusType.permanentlyDenied:
        return AppBanner(
          title: context.l10n.locationBlockedTitle,
          message: context.l10n.locationBlockedMessage,
          variant: AppBannerVariant.error,
          action: AppButton(
            label: context.l10n.openSettingsAction,
            variant: AppButtonVariant.secondary,
            onPressed: () =>
                context.read<LocationPermissionCubit>().openSettings(),
          ),
        );
      case LocationPermissionStatusType.failure:
        return AppBanner(
          title: context.l10n.locationUnavailableTitle,
          message: _locationFailureMessage(context, state.failureReason),
          variant: AppBannerVariant.error,
        );
      case LocationPermissionStatusType.requesting:
      case LocationPermissionStatusType.granted:
      case LocationPermissionStatusType.initial:
        return null;
    }
  }
}

class _ClientHeaderCard extends StatelessWidget {
  const _ClientHeaderCard({
    required this.clientName,
    required this.onProfileTap,
  });

  final String clientName;
  final VoidCallback onProfileTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      margin: EdgeInsets.zero,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.clientHomeGreeting(clientName),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  context.l10n.clientHomeSubtitle,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Icon(
                      Icons.place_outlined,
                      size: 18,
                      color: colorScheme.primary,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Text(
                      context.l10n.clientHomeServiceArea,
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onProfileTap,
            icon: const Icon(Icons.person_outline),
            tooltip: context.l10n.accountAction,
          ),
        ],
      ),
    );
  }
}

class _DestinationInputCard extends StatelessWidget {
  const _DestinationInputCard({
    required this.controller,
  });

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.destinationInputTitle,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: AppSpacing.sm),
        AppTextField(
          controller: controller,
          labelText: context.l10n.destinationInputLabel,
          hintText: context.l10n.destinationInputHint,
          prefixIcon: const Icon(Icons.search),
          textInputAction: TextInputAction.search,
          onSubmitted: (_) {
            debugPrint('ClientHomePage: destination input submitted.');
          },
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          context.l10n.destinationInputHelper,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
      ],
    );
  }
}

class _DriversBottomSheet extends StatefulWidget {
  const _DriversBottomSheet({
    required this.clientId,
    required this.clientName,
  });

  final String clientId;
  final String clientName;

  @override
  State<_DriversBottomSheet> createState() => _DriversBottomSheetState();
}

class _DriversBottomSheetState extends State<_DriversBottomSheet> {
  final TextEditingController _destinationController = TextEditingController();

  @override
  void dispose() {
    _destinationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: AppSheetSizes.half,
      minChildSize: AppSheetSizes.peek,
      maxChildSize: AppSheetSizes.full,
      builder: (context, controller) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: AppCard(
            padding: EdgeInsets.zero,
            child: CustomScrollView(
              controller: controller,
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          context.l10n.clientHomeSheetTitle,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const Icon(Icons.keyboard_arrow_up),
                      ],
                    ),
                  ),
                ),
                const SliverToBoxAdapter(child: Divider(height: 1)),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: _DestinationInputCard(
                      controller: _destinationController,
                    ),
                  ),
                ),
                BlocBuilder<DriversBloc, DriversState>(
                  builder: (context, state) {
                    if (state.status == DriversStatus.loading ||
                        state.status == DriversStatus.initial) {
                      return const SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(child: AppLoadingIndicator()),
                      );
                    }

                    if (state.status == DriversStatus.failure) {
                      return SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.all(AppSpacing.lg),
                            child: AppBanner(
                              title: context.l10n.driversUnavailableTitle,
                              message: _driversFailureMessage(
                                context,
                                state.failureReason,
                              ),
                              variant: AppBannerVariant.error,
                            ),
                          ),
                        ),
                      );
                    }

                    if (state.drivers.isEmpty) {
                      return SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(
                          child: Text(
                            context.l10n.noDriversAvailable,
                          ),
                        ),
                      );
                    }

                    return SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          if (index.isOdd) {
                            return const Divider(height: 1);
                          }

                          final driver = state.drivers[index ~/ 2];
                          final isSelected =
                              driver.id == state.selectedDriverId;
                          final colorScheme = Theme.of(context).colorScheme;
                          return Material(
                            color: isSelected
                                ? colorScheme.primaryContainer
                                : Colors.transparent,
                            child: AppListTile(
                              title: driver.name,
                              subtitle:
                                  '${driver.vehicleModel} • ${driver.vehiclePlate}',
                              size: AppListTileSize.compact,
                              leading: CircleAvatar(
                                backgroundColor: isSelected
                                    ? colorScheme.primary
                                    : colorScheme.surfaceTint,
                                child: Text(driver.name.substring(0, 1)),
                              ),
                              trailing: Icon(
                                isSelected
                                    ? Icons.check_circle
                                    : Icons.radio_button_unchecked,
                                color: isSelected
                                    ? colorScheme.primary
                                    : colorScheme.outlineVariant,
                              ),
                              onTap: () => _selectDriver(
                                context,
                                driver.id,
                              ),
                            ),
                          );
                        },
                        childCount: (state.drivers.length * 2) - 1,
                      ),
                    );
                  },
                ),
                SliverToBoxAdapter(
                  child: Padding(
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

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (selectedDriver == null)
                              Padding(
                                padding: const EdgeInsets.only(
                                  bottom: AppSpacing.sm,
                                ),
                                child: Text(
                                  context.l10n.selectDriverToContinueHelper,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .onSurfaceVariant,
                                      ),
                                ),
                              )
                            else
                              Padding(
                                padding: const EdgeInsets.only(
                                  bottom: AppSpacing.sm,
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.check_circle,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .primary,
                                    ),
                                    const SizedBox(width: AppSpacing.sm),
                                    Text(
                                      context.l10n.driverSelectedLabel,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color: Theme.of(context)
                                                .colorScheme
                                                .onSurfaceVariant,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            AppButton(
                              label: selectedDriver == null
                                  ? context.l10n.requestTripCta
                                  : context.l10n.continueWithDriverCta(
                                      selectedDriver.name,
                                    ),
                              size: AppButtonSize.lg,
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
                                            clientId: widget.clientId,
                                            clientName: widget.clientName,
                                            driver: selectedDriver,
                                            driverLocation: selectedLocation,
                                            destinationLabel: _destinationLabel,
                                          ),
                                        ),
                                      );
                                    },
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String? get _destinationLabel {
    final trimmed = _destinationController.text.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}

String _driversFailureMessage(
  BuildContext context,
  DriversFailureReason? reason,
) {
  final l10n = context.l10n;
  switch (reason ?? DriversFailureReason.loadFailed) {
    case DriversFailureReason.loadFailed:
      return l10n.driversLoadFailedMessage;
  }
}

String _locationFailureMessage(
  BuildContext context,
  LocationPermissionFailureReason? reason,
) {
  final l10n = context.l10n;
  switch (reason ?? LocationPermissionFailureReason.checkFailed) {
    case LocationPermissionFailureReason.checkFailed:
      return l10n.locationPermissionCheckFailed;
    case LocationPermissionFailureReason.requestFailed:
      return l10n.locationPermissionRequestFailed;
    case LocationPermissionFailureReason.openSettingsFailed:
      return l10n.locationPermissionOpenSettingsFailed;
  }
}

void _selectDriver(BuildContext context, String driverId) {
  debugPrint('ClientHomePage: selecting driverId=$driverId.');
  HapticFeedback.selectionClick();
  context.read<DriversBloc>().add(DriverSelected(driverId));
}

Future<void> _openAccountSheet(
  BuildContext context,
  String clientName,
) async {
  await AppAccountSheet.show(
    context: context,
    userName: clientName,
    onSignOut: () => _confirmSignOut(context),
  );
}

Future<void> _confirmSignOut(BuildContext context) async {
  final l10n = context.l10n;
  final shouldSignOut = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l10n.logoutConfirmTitle),
      content: Text(l10n.logoutConfirmMessage),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.cancelAction),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.logoutAction),
        ),
      ],
    ),
  );

  if (shouldSignOut != true) {
    return;
  }

  debugPrint('ClientHomePage: signing out.');
  try {
    await serviceLocator<SignOutUseCase>().execute();
    if (!context.mounted) {
      return;
    }
    Navigator.of(context).pushNamedAndRemoveUntil(
      AppRoutes.login,
      (route) => false,
      arguments: AppRole.guest,
    );
  } catch (error) {
    debugPrint('ClientHomePage: sign-out failed: $error');
    if (!context.mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.logoutFailedMessage)),
    );
  }
}
