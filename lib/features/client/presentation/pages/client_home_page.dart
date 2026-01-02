import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../app/di/injection.dart';
import '../../../../app/l10n/app_localizations_ext.dart';
import '../../../../app/l10n/map_availability_messages.dart';
import '../../../../app/router/app_role.dart';
import '../../../../app/router/routes.dart';
import '../../../../app/theme/sheet_sizes.dart';
import '../../../../app/theme/spacing.dart';
import '../../../../app/widgets/app_account_sheet.dart';
import '../../../../app/widgets/app_banner.dart';
import '../../../../app/widgets/app_button.dart';
import '../../../../app/widgets/app_card.dart';
import '../../../../app/widgets/app_list_tile.dart';
import '../../../../app/widgets/app_loading_indicator.dart';
import '../../../../app/widgets/app_text_field.dart';
import '../../../../app/theme/elevation.dart';
import '../../../auth/domain/use_cases/get_current_user.dart';
import '../../../auth/domain/use_cases/sign_out.dart';
import '../../../location/domain/usecases/watch_device_location.dart';
import '../../../location/domain/usecases/get_place_name.dart';
import '../../../location/domain/entities/place_search_result.dart';
import '../../../location/presentation/cubit/device_location_cubit.dart';
import '../../../location/presentation/cubit/device_location_state.dart';
import '../../../location/presentation/cubit/location_permission_cubit.dart';
import '../../../location/presentation/cubit/location_permission_failure_reason.dart';
import '../../../location/presentation/cubit/location_permission_state.dart';
import '../../../location/presentation/cubit/place_search_cubit.dart';
import '../../../location/presentation/cubit/place_search_state.dart';
import '../../../map/domain/use_cases/get_map_availability.dart';
import '../../../map/presentation/bloc/map_availability_cubit.dart';
import '../../../map/presentation/bloc/map_availability_state.dart';
import '../../../map/presentation/styles/map_style.dart';
import '../../../map/presentation/widgets/map_view.dart';
import '../../../trips/domain/entities/destination_suggestion.dart';
import '../../../trips/presentation/cubit/destination_suggestions_cubit.dart';
import '../../../trips/presentation/cubit/destination_suggestions_state.dart';
import '../../../trips/presentation/pages/ride_options_page.dart';

class ClientHomePage extends StatefulWidget {
  const ClientHomePage({super.key});

  @override
  State<ClientHomePage> createState() => _ClientHomePageState();
}

class _ClientHomePageState extends State<ClientHomePage> {
  String? _clientId;
  String? _clientName;
  bool _didSetDefaultName = false;

  @override
  void initState() {
    super.initState();
    final account = serviceLocator<GetCurrentUserUseCase>().execute();
    _clientName = account?.name;
    _clientId = account?.id;
    if (account == null) {
      _clientId = 'client-session-${DateTime.now().millisecondsSinceEpoch}';
      debugPrint(
        'ClientHomePage: no authenticated user available, '
        'using session id $_clientId.',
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
          create: (_) => MapAvailabilityCubit(
            useCase: serviceLocator<GetMapAvailabilityUseCase>(),
          )..loadAvailability(),
        ),
        BlocProvider(
          create: (_) =>
              serviceLocator<LocationPermissionCubit>()..initialize(),
        ),
        BlocProvider(
          create: (_) => DeviceLocationCubit(
            watchDeviceLocationUseCase:
                serviceLocator<WatchDeviceLocationUseCase>(),
          ),
        ),
        BlocProvider(
          create: (_) => serviceLocator<DestinationSuggestionsCubit>()..load(),
        ),
        BlocProvider(
          create: (_) => serviceLocator<PlaceSearchCubit>(),
        ),
      ],
      child: _ClientHomeView(
        clientId: _clientId,
        clientName: _clientName ?? context.l10n.defaultClientName,
      ),
    );
  }
}

class _ClientHomeView extends StatefulWidget {
  const _ClientHomeView({
    required this.clientName,
    required this.clientId,
  });

  final String? clientId;
  final String clientName;

  @override
  State<_ClientHomeView> createState() => _ClientHomeViewState();
}

class _ClientHomeViewState extends State<_ClientHomeView> {
  static const CameraPosition _fallbackCameraPosition = CameraPosition(
    target: LatLng(37.7749, -122.4194),
    zoom: 14.5,
  );

  GoogleMapController? _mapController;
  LatLng _mapCenter = _fallbackCameraPosition.target;
  LatLng? _currentLocation;
  LatLng? _lastResolvedDestination;
  LatLng? _lastResolvedPickup;
  Timer? _destinationResolveDebounce;
  String? _pickupPlaceName;
  String? _destinationPlaceName;
  String? _clientId;
  bool _mapReady = false;
  bool _hasUserMovedMap = false;
  bool _isCameraUpdateInProgress = false;
  bool _isSheetExpanded = false;
  bool _hasOpenedRidePlanner = false;

  GetPlaceNameUseCase get _placeNameUseCase =>
      serviceLocator<GetPlaceNameUseCase>();

  @override
  void initState() {
    super.initState();
    _clientId = widget.clientId;
  }

  @override
  void didUpdateWidget(covariant _ClientHomeView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.clientId != widget.clientId) {
      _clientId = widget.clientId;
    }
  }

  @override
  void dispose() {
    _mapController?.dispose();
    _destinationResolveDebounce?.cancel();
    super.dispose();
  }

  void _handleLocationPermission(LocationPermissionState state) {
    if (state.status == LocationPermissionStatusType.granted) {
      context.read<DeviceLocationCubit>().start();
    }
    if (state.status == LocationPermissionStatusType.denied ||
        state.status == LocationPermissionStatusType.permanentlyDenied) {
      context.read<DeviceLocationCubit>().stop();
    }
  }

  void _handleLocationUpdate(DeviceLocationState state) {
    if (state.status != DeviceLocationStatus.active || state.location == null) {
      return;
    }
    final location = state.location!;
    final newPosition = LatLng(location.latitude, location.longitude);
    if (_currentLocation == newPosition) {
      return;
    }
    setState(() {
      _currentLocation = newPosition;
      if (!_hasUserMovedMap) {
        _mapCenter = newPosition;
      }
    });
    _resolvePickupPlaceName(newPosition);
    debugPrint(
      'ClientHomePage: location updated to '
      '${newPosition.latitude},${newPosition.longitude}.',
    );
    if (_mapReady && !_hasUserMovedMap) {
      _updateCamera(newPosition);
    }
  }

  void _handleMapCreated(GoogleMapController controller) {
    _mapController = controller;
    _mapReady = true;
    final target = _currentLocation ?? _mapCenter;
    debugPrint(
      'ClientHomePage: map ready at '
      '${target.latitude},${target.longitude}.',
    );
    _updateCamera(target, animate: false);
  }

  Future<void> _updateCamera(LatLng target, {bool animate = true}) async {
    if (!_mapReady) {
      return;
    }
    _isCameraUpdateInProgress = true;
    if (animate) {
      await _mapController?.animateCamera(CameraUpdate.newLatLng(target));
    } else {
      await _mapController?.moveCamera(CameraUpdate.newLatLng(target));
    }
    _isCameraUpdateInProgress = false;
  }

  void _handleCameraMove(CameraPosition position) {
    if (_isCameraUpdateInProgress) {
      return;
    }
    final target = position.target;
    setState(() {
      _mapCenter = target;
      _destinationPlaceName = null;
      if (!_hasUserMovedMap) {
        _hasUserMovedMap = true;
        debugPrint('ClientHomePage: map moved by user interaction.');
      }
    });
  }

  void _handleCameraIdle() {
    if (!_hasUserMovedMap) {
      return;
    }
    _destinationResolveDebounce?.cancel();
    _destinationResolveDebounce = Timer(
      const Duration(milliseconds: 350),
      () => _resolveDestinationPlaceName(_mapCenter),
    );
  }

  Future<void> _recenterOnUser() async {
    final location = _currentLocation;
    if (location == null) {
      debugPrint('ClientHomePage: recenter requested without location.');
      return;
    }
    debugPrint('ClientHomePage: recentring map on user location.');
    setState(() {
      _mapCenter = location;
      _hasUserMovedMap = false;
      _destinationPlaceName = null;
    });
    await _updateCamera(location);
    await _resolvePickupPlaceName(location);
  }

  void _handleSheetExpansionChanged(bool isExpanded) {
    if (_isSheetExpanded == isExpanded) {
      return;
    }
    setState(() {
      _isSheetExpanded = isExpanded;
      if (isExpanded) {
        _hasOpenedRidePlanner = true;
      }
    });
    debugPrint(
      'ClientHomePage: ride planner sheet '
      '${isExpanded ? 'expanded' : 'collapsed'}.',
    );
  }

  String? get _pickupLabel => _pickupPlaceName;

  String? get _destinationLabel => _destinationPlaceName;

  bool get _shouldConfirmDestination =>
      _hasOpenedRidePlanner &&
      _pickupPlaceName != null &&
      _destinationPlaceName != null;

  Future<void> _resolvePickupPlaceName(LatLng location) async {
    if (_lastResolvedPickup == location) {
      return;
    }
    _lastResolvedPickup = location;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final placeName = await _placeNameUseCase.execute(
      latitude: location.latitude,
      longitude: location.longitude,
      locale: locale,
    );
    if (!mounted) {
      return;
    }
    setState(() {
      _pickupPlaceName = placeName ?? context.l10n.pickupInputHint;
    });
  }

  Future<void> _resolveDestinationPlaceName(LatLng target) async {
    if (_lastResolvedDestination == target) {
      return;
    }
    _lastResolvedDestination = target;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final placeName = await _placeNameUseCase.execute(
      latitude: target.latitude,
      longitude: target.longitude,
      locale: locale,
    );
    if (!mounted) {
      return;
    }
    setState(() {
      _destinationPlaceName =
          placeName ?? context.l10n.clientHomeSelectedLocationLabel;
    });
  }

  void _openRideOptions(PlaceSearchResult destination) {
    final pickup = _currentLocation ?? _mapCenter;
    final pickupLabel = _pickupLabel ?? context.l10n.pickupLabel;
    final clientId = _clientId ??
        'client-session-${DateTime.now().millisecondsSinceEpoch}';
    if (_clientId == null) {
      _clientId = clientId;
      debugPrint('ClientHomePage: generated client id $clientId.');
    }
    debugPrint(
      'ClientHomePage: navigating to ride options for ${destination.id}.',
    );
    Navigator.of(context).pushNamed(
      AppRoutes.trip,
      arguments: RideOptionsArguments(
        pickup: pickup,
        destination: LatLng(destination.latitude, destination.longitude),
        pickupLabel: pickupLabel,
        destinationLabel: destination.label,
        clientId: clientId,
        clientName: widget.clientName,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<LocationPermissionCubit, LocationPermissionState>(
          listener: (context, state) => _handleLocationPermission(state),
        ),
        BlocListener<DeviceLocationCubit, DeviceLocationState>(
          listener: (context, state) => _handleLocationUpdate(state),
        ),
      ],
      child: Stack(
        children: [
          MediaQuery.removeViewInsets(
            context: context,
            removeBottom: true,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final mapPaddingBottom =
                    constraints.maxHeight * AppSheetSizes.peek;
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

                    return BlocBuilder<DeviceLocationCubit,
                        DeviceLocationState>(
                      builder: (context, locationState) {
                        if (_currentLocation == null &&
                            locationState.status ==
                                DeviceLocationStatus.active &&
                            locationState.location != null) {
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            if (!mounted) {
                              return;
                            }
                            debugPrint(
                              'ClientHomePage: seeding map camera with device '
                              'location before initial render.',
                            );
                            _handleLocationUpdate(locationState);
                          });
                        }
                        final cameraTarget = locationState.location == null
                            ? _mapCenter
                            : LatLng(
                                locationState.location!.latitude,
                                locationState.location!.longitude,
                              );
                        return MapView(
                          markers: const {},
                          cameraPosition: CameraPosition(
                            target: cameraTarget,
                            zoom: _fallbackCameraPosition.zoom,
                          ),
                          myLocationEnabled: locationState.status ==
                              DeviceLocationStatus.active,
                          onCameraMove: _handleCameraMove,
                          onCameraIdle: _handleCameraIdle,
                          onMapCreated: _handleMapCreated,
                          mapStyle: MapStyle.premium,
                          padding: EdgeInsets.only(
                            bottom: mapPaddingBottom,
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
          if (!_isSheetExpanded)
            Positioned(
              right: AppSpacing.lg,
              bottom: (MediaQuery.sizeOf(context).height *
                      AppSheetSizes.peek) +
                  AppSpacing.md,
              child: Material(
                color: Theme.of(context).colorScheme.surface,
                shape: const CircleBorder(),
                elevation: AppElevation.card,
                child: IconButton(
                  onPressed:
                      _currentLocation == null ? null : _recenterOnUser,
                  icon: const Icon(Icons.my_location_outlined),
                  tooltip: context.l10n.clientHomeRecenterAction,
                ),
              ),
            ),
          if (!_isSheetExpanded)
            const _MapCenteredPin(sheetExtent: AppSheetSizes.peek),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: BlocBuilder<LocationPermissionCubit,
                  LocationPermissionState>(
                builder: (context, permissionState) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Align(
                        alignment: Alignment.centerRight,
                        child: Material(
                          color: Theme.of(context).colorScheme.surface,
                          shape: const CircleBorder(),
                          elevation: AppElevation.card,
                          child: IconButton(
                            onPressed: () => _openAccountSheet(
                              context,
                              widget.clientName,
                            ),
                            icon: const Icon(Icons.person_outline),
                            tooltip: context.l10n.accountAction,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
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
            child: _RidePlanningBottomSheet(
              pickupLabel: _pickupLabel,
              destinationLabel: _destinationLabel,
              shouldConfirmDestination: _shouldConfirmDestination,
              onExpansionChanged: _handleSheetExpansionChanged,
              onPlaceSelected: _openRideOptions,
            ),
          ),
        ],
      ),
    );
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

class _RidePlanningBottomSheet extends StatefulWidget {
  const _RidePlanningBottomSheet({
    required this.pickupLabel,
    required this.destinationLabel,
    required this.shouldConfirmDestination,
    required this.onExpansionChanged,
    required this.onPlaceSelected,
  });

  final String? pickupLabel;
  final String? destinationLabel;
  final bool shouldConfirmDestination;
  final ValueChanged<bool> onExpansionChanged;
  final ValueChanged<PlaceSearchResult> onPlaceSelected;

  @override
  State<_RidePlanningBottomSheet> createState() =>
      _RidePlanningBottomSheetState();
}

class _RidePlanningBottomSheetState extends State<_RidePlanningBottomSheet> {
  final TextEditingController _pickupController = TextEditingController();
  final TextEditingController _destinationController =
      TextEditingController();
  final FocusNode _destinationFocusNode = FocusNode();
  final DraggableScrollableController _sheetController =
      DraggableScrollableController();
  bool _isExpanded = false;
  bool _hasEditedDestination = false;
  bool _hasEditedPickup = false;

  @override
  void dispose() {
    _pickupController.dispose();
    _destinationController.dispose();
    _destinationFocusNode.dispose();
    _sheetController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant _RidePlanningBottomSheet oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_hasEditedPickup && widget.pickupLabel != null) {
      _pickupController.text = widget.pickupLabel!;
    }
    if (!_hasEditedDestination) {
      if (widget.destinationLabel == null) {
        if (oldWidget.destinationLabel != null) {
          _destinationController.clear();
        }
      } else {
        _destinationController.text = widget.destinationLabel!;
      }
    } else if (!_destinationFocusNode.hasFocus &&
        widget.destinationLabel != null) {
      _destinationController.text = widget.destinationLabel!;
    }
  }

  void _expandSheet() {
    _sheetController.animateTo(
      AppSheetSizes.fullScreen,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOut,
    );
  }

  void _collapseSheet() {
    _sheetController.animateTo(
      AppSheetSizes.peek,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
    );
  }

  void _handleExpandedState(bool expanded) {
    if (_isExpanded == expanded) {
      return;
    }
    setState(() {
      _isExpanded = expanded;
    });
    widget.onExpansionChanged(expanded);
    if (expanded) {
      if (widget.pickupLabel != null && !_hasEditedPickup) {
        _pickupController.text = widget.pickupLabel!;
      }
      if (widget.destinationLabel != null && !_hasEditedDestination) {
        _destinationController.text = widget.destinationLabel!;
      }
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _destinationFocusNode.requestFocus();
        }
      });
    }
  }

  void _confirmDestination() {
    debugPrint('ClientHomePage: destination confirmed.');
    _collapseSheet();
  }

  @override
  Widget build(BuildContext context) {
    return NotificationListener<DraggableScrollableNotification>(
      onNotification: (notification) {
        final isExpanded =
            notification.extent >= AppSheetSizes.fullScreen - 0.01;
        _handleExpandedState(isExpanded);
        return false;
      },
      child: DraggableScrollableSheet(
        controller: _sheetController,
        initialChildSize: AppSheetSizes.peek,
        minChildSize: AppSheetSizes.peek,
        maxChildSize: AppSheetSizes.fullScreen,
        snap: true,
        snapSizes: const [AppSheetSizes.peek, AppSheetSizes.fullScreen],
        builder: (context, controller) {
          final bottomInset = MediaQuery.of(context).padding.bottom;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: SizedBox.expand(
              child: AppCard(
                padding: EdgeInsets.zero,
                margin: EdgeInsets.zero,
                child: ListView(
                  controller: controller,
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.lg,
                    AppSpacing.lg,
                    AppSpacing.lg + (_isExpanded ? bottomInset : 0),
                  ),
                  children: [
                    const _SheetHandle(),
                    const SizedBox(height: AppSpacing.md),
                    if (_isExpanded)
                      _ExpandedRidePlanner(
                        pickupController: _pickupController,
                        destinationController: _destinationController,
                        destinationFocusNode: _destinationFocusNode,
                        shouldConfirmDestination:
                            widget.shouldConfirmDestination,
                        onBack: _collapseSheet,
                        onConfirmDestination: _confirmDestination,
                        onPickupChanged: (value) {
                          _hasEditedPickup = true;
                          debugPrint('ClientHomePage: pickup input updated.');
                        },
                        onDestinationChanged: (value) {
                          _hasEditedDestination = true;
                          context.read<PlaceSearchCubit>().search(
                                query: value,
                                locale: Localizations.localeOf(context)
                                    .toLanguageTag(),
                              );
                          if (value.isNotEmpty) {
                            debugPrint(
                              'ClientHomePage: destination input updated.',
                            );
                          }
                        },
                        onSuggestionSelected: _applySuggestion,
                        onPlaceSelected: _applyPlaceMatch,
                      )
                    else
                      _CollapsedRidePlanner(
                        destinationController: _destinationController,
                        shouldConfirmDestination:
                            widget.shouldConfirmDestination,
                        onExpand: _expandSheet,
                        onConfirmDestination: _confirmDestination,
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _applySuggestion(DestinationSuggestion suggestion) {
    final label = _suggestionLabel(context, suggestion.type);
    _destinationController.text = label;
    _hasEditedDestination = true;
    debugPrint('ClientHomePage: suggestion selected ${suggestion.id}.');
  }

  void _applyPlaceMatch(PlaceSearchResult match) {
    _destinationController.text = match.label;
    _hasEditedDestination = true;
    debugPrint('ClientHomePage: place match selected ${match.id}.');
    context.read<PlaceSearchCubit>().search(
          query: '',
          locale: Localizations.localeOf(context).toLanguageTag(),
        );
    widget.onPlaceSelected(match);
  }
}

class _CollapsedRidePlanner extends StatelessWidget {
  const _CollapsedRidePlanner({
    required this.destinationController,
    required this.shouldConfirmDestination,
    required this.onExpand,
    required this.onConfirmDestination,
  });

  final TextEditingController destinationController;
  final bool shouldConfirmDestination;
  final VoidCallback onExpand;
  final VoidCallback onConfirmDestination;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return GestureDetector(
      onTap: onExpand,
      behavior: HitTestBehavior.translucent,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.clientHomeSetDestinationTitle,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.clientHomeDragMapHint,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: AppSpacing.md),
          AbsorbPointer(
            child: AppTextField(
              controller: destinationController,
              hintText: l10n.destinationInputTitle,
              prefixIcon: const Icon(Icons.search),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: shouldConfirmDestination
                ? l10n.confirmDestinationCta
                : l10n.clientHomeSearchDestinationCta,
            size: AppButtonSize.lg,
            isFullWidth: true,
            onPressed: () {
              if (shouldConfirmDestination) {
                onConfirmDestination();
              } else {
                debugPrint('ClientHomePage: ride planner sheet expanded.');
                onExpand();
              }
            },
          ),
        ],
      ),
    );
  }
}

class _ExpandedRidePlanner extends StatelessWidget {
  const _ExpandedRidePlanner({
    required this.pickupController,
    required this.destinationController,
    required this.destinationFocusNode,
    required this.shouldConfirmDestination,
    required this.onBack,
    required this.onConfirmDestination,
    required this.onPickupChanged,
    required this.onDestinationChanged,
    required this.onSuggestionSelected,
    required this.onPlaceSelected,
  });

  final TextEditingController pickupController;
  final TextEditingController destinationController;
  final FocusNode destinationFocusNode;
  final bool shouldConfirmDestination;
  final VoidCallback onBack;
  final VoidCallback onConfirmDestination;
  final ValueChanged<String> onPickupChanged;
  final ValueChanged<String> onDestinationChanged;
  final ValueChanged<DestinationSuggestion> onSuggestionSelected;
  final ValueChanged<PlaceSearchResult> onPlaceSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final searchState = context.watch<PlaceSearchCubit>().state;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            IconButton(
              onPressed: onBack,
              icon: const Icon(Icons.arrow_back),
              tooltip: l10n.backAction,
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              l10n.clientHomePlanRideTitle,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        AppTextField(
          controller: pickupController,
          labelText: l10n.pickupLabel,
          hintText: l10n.pickupInputHint,
          prefixIcon: const Icon(Icons.my_location_outlined),
          textInputAction: TextInputAction.next,
          onChanged: onPickupChanged,
        ),
        const SizedBox(height: AppSpacing.sm),
        AppTextField(
          controller: destinationController,
          focusNode: destinationFocusNode,
          labelText: l10n.destinationInputLabel,
          hintText: l10n.destinationInputHint,
          prefixIcon: const Icon(Icons.search),
          textInputAction: TextInputAction.search,
          onChanged: onDestinationChanged,
        ),
        const SizedBox(height: AppSpacing.md),
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: destinationController,
          builder: (context, value, child) {
            final query = value.text.trim();
            final shouldShowMatches =
                query.isNotEmpty && searchState.query == query;
            if (shouldShowMatches) {
              return _DestinationMatchesSection(
                state: searchState,
                onMatchSelected: onPlaceSelected,
              );
            }
            return child ?? const SizedBox.shrink();
          },
          child: _DestinationSuggestionsSection(
            onSuggestionSelected: onSuggestionSelected,
          ),
        ),
        if (shouldConfirmDestination) ...[
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: l10n.confirmDestinationCta,
            size: AppButtonSize.lg,
            isFullWidth: true,
            onPressed: onConfirmDestination,
          ),
        ],
      ],
    );
  }
}

class _DestinationSuggestionsSection extends StatelessWidget {
  const _DestinationSuggestionsSection({
    required this.onSuggestionSelected,
  });

  final ValueChanged<DestinationSuggestion> onSuggestionSelected;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DestinationSuggestionsCubit,
        DestinationSuggestionsState>(
      builder: (context, state) {
        if (state.status == DestinationSuggestionsStatus.loading ||
            state.status == DestinationSuggestionsStatus.initial) {
          return const Center(child: AppLoadingIndicator());
        }

        if (state.status == DestinationSuggestionsStatus.failure) {
          return AppBanner(
            title: context.l10n.clientHomeSuggestedDestinationsTitle,
            message: context.l10n.destinationSuggestionsLoadFailedMessage,
            variant: AppBannerVariant.error,
          );
        }

        final recent = state.suggestions
            .where(
              (suggestion) =>
                  suggestion.category == DestinationSuggestionCategory.recent,
            )
            .toList(growable: false);
        final suggested = state.suggestions
            .where(
              (suggestion) =>
                  suggestion.category ==
                  DestinationSuggestionCategory.suggested,
            )
            .toList(growable: false);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (recent.isNotEmpty)
              _DestinationSuggestionGroup(
                title: context.l10n.clientHomeRecentDestinationsTitle,
                suggestions: recent,
                onSuggestionSelected: onSuggestionSelected,
              ),
            if (recent.isNotEmpty && suggested.isNotEmpty)
              const SizedBox(height: AppSpacing.md),
            if (suggested.isNotEmpty)
              _DestinationSuggestionGroup(
                title: context.l10n.clientHomeSuggestedDestinationsTitle,
                suggestions: suggested,
                onSuggestionSelected: onSuggestionSelected,
              ),
          ],
        );
      },
    );
  }
}

class _DestinationMatchesSection extends StatelessWidget {
  const _DestinationMatchesSection({
    required this.state,
    required this.onMatchSelected,
  });

  final PlaceSearchState state;
  final ValueChanged<PlaceSearchResult> onMatchSelected;

  @override
  Widget build(BuildContext context) {
    if (state.status == PlaceSearchStatus.loading) {
      return const Center(child: AppLoadingIndicator());
    }

    if (state.status == PlaceSearchStatus.failure) {
      return AppBanner(
        title: context.l10n.clientHomeMatchedLocationsTitle,
        message: context.l10n.clientHomeMatchedLocationsLoadFailedMessage,
        variant: AppBannerVariant.error,
      );
    }

    if (state.results.isEmpty) {
      return AppBanner(
        title: context.l10n.clientHomeMatchedLocationsTitle,
        message: context.l10n.clientHomeMatchedLocationsEmptyMessage,
        variant: AppBannerVariant.info,
      );
    }

    return _DestinationMatchGroup(
      title: context.l10n.clientHomeMatchedLocationsTitle,
      matches: state.results,
      onMatchSelected: onMatchSelected,
    );
  }
}

class _DestinationMatchGroup extends StatelessWidget {
  const _DestinationMatchGroup({
    required this.title,
    required this.matches,
    required this.onMatchSelected,
  });

  final String title;
  final List<PlaceSearchResult> matches;
  final ValueChanged<PlaceSearchResult> onMatchSelected;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: AppSpacing.sm),
        AppCard(
          margin: EdgeInsets.zero,
          padding: EdgeInsets.zero,
          child: Column(
            children: List.generate(matches.length, (index) {
              final match = matches[index];
              final isLast = index == matches.length - 1;
              return Column(
                children: [
                  AppListTile(
                    title: match.label,
                    size: AppListTileSize.compact,
                    leading: Icon(
                      Icons.place_outlined,
                      color: colorScheme.primary,
                    ),
                    trailing: Icon(
                      Icons.arrow_forward_ios,
                      size: 14,
                      color: colorScheme.outline,
                    ),
                    onTap: () => onMatchSelected(match),
                  ),
                  if (!isLast) const Divider(height: 1),
                ],
              );
            }),
          ),
        ),
      ],
    );
  }
}

class _DestinationSuggestionGroup extends StatelessWidget {
  const _DestinationSuggestionGroup({
    required this.title,
    required this.suggestions,
    required this.onSuggestionSelected,
  });

  final String title;
  final List<DestinationSuggestion> suggestions;
  final ValueChanged<DestinationSuggestion> onSuggestionSelected;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: AppSpacing.sm),
        AppCard(
          margin: EdgeInsets.zero,
          padding: EdgeInsets.zero,
          child: Column(
            children: List.generate(suggestions.length, (index) {
              final suggestion = suggestions[index];
              final isLast = index == suggestions.length - 1;
              return Column(
                children: [
                  AppListTile(
                    title: _suggestionLabel(context, suggestion.type),
                    subtitle: _suggestionSubtitle(context, suggestion.type),
                    size: AppListTileSize.compact,
                    leading: Icon(
                      _suggestionIcon(suggestion.type),
                      color: colorScheme.primary,
                    ),
                    trailing: Icon(
                      Icons.arrow_forward_ios,
                      size: 14,
                      color: colorScheme.outline,
                    ),
                    onTap: () => onSuggestionSelected(suggestion),
                  ),
                  if (!isLast) const Divider(height: 1),
                ],
              );
            }),
          ),
        ),
      ],
    );
  }
}

class _SheetHandle extends StatelessWidget {
  const _SheetHandle();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 48,
        height: 4,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.outlineVariant,
          borderRadius: BorderRadius.circular(999),
        ),
      ),
    );
  }
}

class _MapCenteredPin extends StatelessWidget {
  const _MapCenteredPin({required this.sheetExtent});

  final double sheetExtent;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final reservedHeight = constraints.maxHeight * sheetExtent;
          final availableHeight = constraints.maxHeight - reservedHeight;
          final topOffset = (availableHeight / 2) - 24;
          return Stack(
            children: [
              Positioned(
                top: topOffset,
                left: 0,
                right: 0,
                child: const _CenteredPin(),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _CenteredPin extends StatelessWidget {
  const _CenteredPin();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Icon(
        Icons.place,
        size: 48,
        color: Theme.of(context).colorScheme.primary,
      ),
    );
  }
}

String _suggestionLabel(
  BuildContext context,
  DestinationSuggestionType type,
) {
  switch (type) {
    case DestinationSuggestionType.home:
      return context.l10n.destinationSuggestionHomeLabel;
    case DestinationSuggestionType.work:
      return context.l10n.destinationSuggestionWorkLabel;
    case DestinationSuggestionType.airport:
      return context.l10n.destinationSuggestionAirportLabel;
    case DestinationSuggestionType.cityCenter:
      return context.l10n.destinationSuggestionCityCenterLabel;
    case DestinationSuggestionType.trainStation:
      return context.l10n.destinationSuggestionTrainStationLabel;
  }
}

String _suggestionSubtitle(
  BuildContext context,
  DestinationSuggestionType type,
) {
  switch (type) {
    case DestinationSuggestionType.home:
      return context.l10n.destinationSuggestionHomeSubtitle;
    case DestinationSuggestionType.work:
      return context.l10n.destinationSuggestionWorkSubtitle;
    case DestinationSuggestionType.airport:
      return context.l10n.destinationSuggestionAirportSubtitle;
    case DestinationSuggestionType.cityCenter:
      return context.l10n.destinationSuggestionCityCenterSubtitle;
    case DestinationSuggestionType.trainStation:
      return context.l10n.destinationSuggestionTrainStationSubtitle;
  }
}

IconData _suggestionIcon(DestinationSuggestionType type) {
  switch (type) {
    case DestinationSuggestionType.home:
      return Icons.home_outlined;
    case DestinationSuggestionType.work:
      return Icons.work_outline;
    case DestinationSuggestionType.airport:
      return Icons.flight_takeoff_outlined;
    case DestinationSuggestionType.cityCenter:
      return Icons.location_city_outlined;
    case DestinationSuggestionType.trainStation:
      return Icons.train_outlined;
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
