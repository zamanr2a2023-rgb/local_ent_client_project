import 'dart:async';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../app/config/app_config.dart';
import '../../../../app/di/injection.dart';
import '../../../../app/home/controller/home_trip_controller.dart';
import '../../../../app/home/home_model_mapper.dart';
import '../../../../app/home/models/map_state.dart';
import '../../../../app/home/models/sheet_behavior_policy.dart';
import '../../../../app/home/models/sheet_model.dart';
import '../../../../app/home/models/ui_event.dart';
import '../../../../app/l10n/app_localizations_ext.dart';
import '../../../../app/theme/app_sheet_tokens.dart';
import '../../../../app/widgets/app_button.dart';
import '../../../../app/widgets/app_sheet_scaffold.dart';
import '../../../../app/widgets/app_state_view.dart';
import '../../../auth/presentation/bloc/session_bloc.dart';
import '../../../auth/presentation/bloc/session_state.dart';
import '../../../fleet/domain/use_cases/fetch_vehicle.dart';
import '../../../location/domain/entities/saved_location.dart';
import '../../../location/domain/entities/location_permission_status.dart';
import '../../../location/domain/entities/place_search_result.dart';
import '../../../location/domain/repositories/saved_locations_repository.dart';
import '../../../location/domain/usecases/get_location_permission_status.dart';
import '../../../location/domain/usecases/get_latest_device_location.dart';
import '../../../location/domain/usecases/get_place_name.dart';
import '../../../location/domain/usecases/open_location_permission_settings.dart';
import '../../../location/domain/usecases/request_location_permission.dart';
import '../../../map/domain/entities/map_availability_reason.dart';
import '../../../map/domain/use_cases/get_map_availability.dart';
import '../../../map/domain/use_cases/load_available_drivers.dart';
import '../../../profiles/domain/use_cases/fetch_user_profile.dart';
import '../../../location/domain/usecases/search_places.dart';
import '../../../trips/domain/use_cases/assign_driver.dart';
import '../../../trips/domain/use_cases/can_request_extension.dart';
import '../../../trips/domain/use_cases/cancel_trip_by_client.dart';
import '../../../trips/domain/use_cases/create_immediate_trip_request.dart';
import '../../../trips/domain/use_cases/request_trip_extension.dart';
import '../../../trips/domain/use_cases/watch_trip.dart';
import '../../../trips/domain/repositories/trips_repository.dart';
import '../../../trips/domain/entities/geo_point.dart';
import '../../../trips/domain/entities/trip.dart';
import '../../../../app/home/controller/trip_ui_state.dart';
import '../bloc/home_search_cubit.dart';
import '../bloc/trip_ui_cubit.dart';
import '../controllers/home_ui_event_controller.dart';
import '../mappers/trip_map_state_mapper.dart';
import '../../domain/use_cases/build_trip_preview.dart';
import '../models/sheet_body_kind.dart';
import '../models/sheet_suggestion.dart';
import '../widgets/map_layer.dart';
import '../widgets/sheet_body_builder.dart';
import '../widgets/sheets/trip_tracking_sheet.dart';

class HomeMapScreen extends StatelessWidget {
  const HomeMapScreen({super.key, this.initialDestination});

  final SavedLocation? initialDestination;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => TripUiCubit(
            getMapAvailabilityUseCase:
                serviceLocator<GetMapAvailabilityUseCase>(),
            loadAvailableDriversUseCase:
                serviceLocator<LoadAvailableDriversUseCase>(),
            createImmediateTripRequestUseCase:
                serviceLocator<CreateImmediateTripRequestUseCase>(),
            assignDriverUseCase: serviceLocator<AssignDriverUseCase>(),
            cancelTripByClientUseCase:
                serviceLocator<CancelTripByClientUseCase>(),
            fetchUserProfileUseCase: serviceLocator<FetchUserProfileUseCase>(),
            fetchVehicleUseCase: serviceLocator<FetchVehicleUseCase>(),
            canRequestExtensionUseCase:
                serviceLocator<CanRequestExtensionUseCase>(),
            requestTripExtensionUseCase:
                serviceLocator<RequestTripExtensionUseCase>(),
            tripsRepository: serviceLocator<TripsRepository>(),
            watchTripUseCase: serviceLocator<WatchTripUseCase>(),
            buildTripPreviewUseCase: serviceLocator<BuildTripPreviewUseCase>(),
            cancellationPolicyService:
                serviceLocator<CancellationPolicyService>(),
            getLatestDeviceLocationUseCase:
                serviceLocator<GetLatestDeviceLocationUseCase>(),
            appConfig: serviceLocator<AppConfig>(),
          ),
        ),
        BlocProvider(
          create: (_) => HomeSearchCubit(
            searchPlacesUseCase: serviceLocator<SearchPlacesUseCase>(),
            getPlaceNameUseCase: serviceLocator<GetPlaceNameUseCase>(),
          ),
        ),
      ],
      child: BlocBuilder<SessionBloc, SessionState>(
        builder: (context, sessionState) {
          final clientId = sessionState is SessionAuthenticated
              ? sessionState.profile.id
              : '';
          return RepositoryProvider(
            create: (context) => HomeUiEventController(
              tripUiCubit: context.read<TripUiCubit>(),
              cancellationPolicyService:
                  serviceLocator<CancellationPolicyService>(),
              clientId: clientId,
              searchCubit: context.read<HomeSearchCubit>(),
              requestLocationPermissionUseCase:
                  serviceLocator<RequestLocationPermissionUseCase>(),
              openLocationPermissionSettingsUseCase:
                  serviceLocator<OpenLocationPermissionSettingsUseCase>(),
            ),
            child: _HomeMapView(initialDestination: initialDestination),
          );
        },
      ),
    );
  }
}

class _HomeMapView extends StatefulWidget {
  const _HomeMapView({this.initialDestination});

  final SavedLocation? initialDestination;

  @override
  State<_HomeMapView> createState() => _HomeMapViewState();
}

class _HomeMapViewState extends State<_HomeMapView>
    with WidgetsBindingObserver {
  static const CameraPosition _defaultCamera = CameraPosition(
    target: LatLng(38.7223, -9.1393),
    zoom: 12,
  );
  static const TripMapStateMapper _tripMapStateMapper = TripMapStateMapper();
  static const SheetBodyBuilder _sheetBodyBuilder = SheetBodyBuilder();

  final GlobalKey<State<AppSheetScaffold>> _sheetScaffoldKey = GlobalKey();
  MapState? _lastMapState;
  List<SavedLocation> _recentLocations = [];
  List<SavedLocation> _favoriteLocations = [];
  double? _sheetExtent;
  LocationPermissionStatus? _locationPermissionStatus;
  bool _locationPermissionCheckFailed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadLocationPermissionStatus();
    final sessionState = context.read<SessionBloc>().state;
    if (sessionState is SessionAuthenticated) {
      context.read<TripUiCubit>().load(clientId: sessionState.profile.id);
      // Load recents/favorites
      _loadSavedLocations(sessionState.profile.id);
      if (widget.initialDestination != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _applyInitialDestination(widget.initialDestination!);
        });
      }
      // Hydrate presentation after initial load attempt
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final controller = context.read<HomeUiEventController>();
        unawaited(controller.hydratePresentation(context));
      });
    }
  }

  Future<void> _loadSavedLocations(String userId) async {
    final repository = serviceLocator<SavedLocationsRepository>();
    try {
      final recents = await repository.fetchRecents(userId: userId);
      final favorites = await repository.fetchFavorites(userId: userId);
      if (mounted) {
        setState(() {
          _recentLocations = recents;
          _favoriteLocations = favorites;
        });
      }
    } catch (e) {
      // Silent failure for stub implementation
    }
  }

  void _applyInitialDestination(SavedLocation destination) {
    log(
      'HomeMapView: applying initial destination ${destination.label}.',
      name: 'HomeMapView',
    );
    final controller = context.read<HomeUiEventController>();
    unawaited(
      controller.handle(
        context,
        SheetActionTriggered(
          actionId: 'select-recent-destination',
          metadata: {
            'latitude': destination.point.latitude,
            'longitude': destination.point.longitude,
            'label': destination.label,
          },
        ),
      ),
    );
  }

  Future<void> _loadLocationPermissionStatus() async {
    final useCase = serviceLocator<GetLocationPermissionStatusUseCase>();
    try {
      final status = await useCase();
      log(
        'HomeMapView: location permission status '
        'granted=${status.isGranted} permanentlyDenied=${status.isPermanentlyDenied}.',
        name: 'HomeMapView',
      );
      if (mounted) {
        setState(() {
          _locationPermissionStatus = status;
          _locationPermissionCheckFailed = false;
        });
      }
    } catch (error, stackTrace) {
      log(
        'HomeMapView: location permission status check failed.',
        name: 'HomeMapView',
        error: error,
        stackTrace: stackTrace,
      );
      if (mounted) {
        setState(() {
          _locationPermissionCheckFailed = true;
        });
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed) {
      _loadLocationPermissionStatus();
      final controller = context.read<HomeUiEventController>();
      unawaited(controller.hydratePresentation(context));
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TripUiCubit, TripUiState>(
      builder: (context, tripUiState) {
        final searchState = context.watch<HomeSearchCubit>().state;
        final myLocationEnabled = _locationPermissionStatus?.isGranted == true;

        // Pickup/destination now come from TripUiState
        // No defaults - user must explicitly select locations
        final activeTrip = tripUiState.activeTrip;
        final pickupPoint = activeTrip?.pickup ?? tripUiState.pickupPoint;
        final destinationPoint =
            activeTrip?.dropoff ?? tripUiState.destinationPoint;

        // Format labels with fallback to "Not selected"
        final pickupLabel = tripUiState.pickupLabel.isNotEmpty
            ? tripUiState.pickupLabel
            : pickupPoint != null
            ? _fallbackLocationLabel(context, pickupPoint)
            : context.l10n.selectPickupTitle;
        final destinationLabel = tripUiState.destinationLabel.isNotEmpty
            ? tripUiState.destinationLabel
            : destinationPoint != null
            ? _fallbackLocationLabel(context, destinationPoint)
            : context.l10n.selectDestinationTitle;

        final mapOverlay = deriveMapOverlayModel(
          state: tripUiState,
          l10n: context.l10n,
          pickupLabel: pickupLabel,
          destinationLabel: destinationLabel,
        );
        final mapState = _tripMapStateMapper.fromOverlay(
          overlay: mapOverlay,
          drivers: tripUiState.drivers,
          activeTrip: activeTrip,
          defaultCamera: _defaultCamera,
          fallbackPickup:
              pickupPoint ??
              GeoPoint(
                latitude: _defaultCamera.target.latitude,
                longitude: _defaultCamera.target.longitude,
              ),
          fallbackDestination:
              destinationPoint ??
              GeoPoint(
                latitude: _defaultCamera.target.latitude,
                longitude: _defaultCamera.target.longitude,
              ),
          routeColor: Theme.of(context).colorScheme.primary,
          pickupLabel: context.l10n.pickupLabel,
          destinationLabel: context.l10n.destinationLabel,
          fitBoundsRevision: tripUiState.mapRecenterRevision,
          previewRoute: tripUiState.previewRoute,
        );
        _logMapState(mapState);
        final homeModel = deriveHomeModel(
          state: tripUiState,
          l10n: context.l10n,
          pickupLabel: pickupLabel,
          destinationLabel: destinationLabel,
          mapState: mapState,
          isMapAvailable: tripUiState.mapStatus != TripUiMapStatus.error,
          mapOverlay: mapOverlay,
        );
        _sheetExtent ??= homeModel.initialSnap;
        final sheetExtentForPadding = _resolveSheetExtent(
          homeModel.snapPoints,
          _sheetExtent ?? homeModel.initialSnap,
        );
        final presentation = _presentationForExtent(
          _sheetExtent ?? homeModel.initialSnap,
        );
        final controller = context.read<HomeUiEventController>();
        void onEvent(UiEvent event) =>
            unawaited(controller.handle(context, event));

        return PopScope(
          canPop: true,
          onPopInvokedWithResult: (didPop, result) {
            if (!didPop) {
              _handleBackButtonPressed(context, tripUiState, onEvent);
            }
          },
          child: SizedBox.expand(
            child: Stack(
              fit: StackFit.expand,
              children: [
                Positioned.fill(
                  child: MapLayer(
                    model: homeModel.map,
                    onEvent: onEvent,
                    sheetExtentForPadding: sheetExtentForPadding,
                    onMapTap: () => _handleMapTap(context),
                    myLocationEnabled: myLocationEnabled,
                  ),
                ),
                Positioned.fill(
                  child: AppSheetScaffold(
                    key: _sheetScaffoldKey,
                    sheet: homeModel.sheet,
                    snapPoints: homeModel.map.snapPoints,
                    onBackDelegate: onEvent,
                    onSnapChanged: (_, extent) => _handleSnapChanged(extent),
                    onSearchFocus: () {
                      (_sheetScaffoldKey.currentState as dynamic)
                          ?.expandToFullOnSearchFocus();
                    },
                    contentBuilder: (context, sheet, scrollController) {
                      return _buildTripSheetContent(
                        context,
                        tripUiState,
                        activeTrip,
                        searchState,
                        onEvent,
                        sheet,
                        presentation,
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

  /// Handle back button press with strict priority order.
  ///
  /// Requirement B: Back priority order (strict)
  /// 1. Dismiss modal (if any)
  /// 2. Enforce policy precedence (noop → collapse → delegate)
  /// 3. Collapse via AppSheetScaffold when allowed
  /// 4. Delegate to controller when policy requires it
  void _handleBackButtonPressed(
    BuildContext context,
    TripUiState tripUiState,
    ValueChanged<UiEvent> onEvent,
  ) {
    final allowedSnaps = SheetBehaviorPolicy.allowedSnapPointsFor(tripUiState);
    log(
      'HomeMapView: back button pressed state=${tripUiState.name} '
      'allowedSnaps=${allowedSnaps.map((snap) => snap.toStringAsFixed(2)).join(",")}',
      name: 'HomeMapView',
    );

    // Priority 1: Dismiss modal if visible
    final rootNavigator = Navigator.of(context, rootNavigator: true);
    final currentRoute = ModalRoute.of(context);
    final isModalVisible =
        rootNavigator.canPop() &&
        (currentRoute == null || !currentRoute.isCurrent);

    if (isModalVisible) {
      _logBackAction(tripUiState: tripUiState, action: 'modal-dismiss');
      rootNavigator.pop();
      return;
    }

    // Priority 2: Dismiss keyboard if visible
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
    final isKeyboardVisible = keyboardHeight > 0;

    if (isKeyboardVisible) {
      _logBackAction(tripUiState: tripUiState, action: 'keyboard-dismiss');
      FocusManager.instance.primaryFocus?.unfocus();
      return;
    }

    if (tripUiState is DestinationSelectionState) {
      log(
        'HomeMapView: back action Phase C delegate path.',
        name: 'HomeMapView',
      );
      _logBackAction(tripUiState: tripUiState, action: 'delegate-controller');
      onEvent(SheetDismissed(sheetId: 'home-sheet'));
      return;
    }

    // Priority 3: Collapse full → half if allowed
    final sheetState = _sheetScaffoldKey.currentState as dynamic;
    final currentExtent = sheetState?.currentExtent as double?;
    if (currentExtent != null) {
      final isAtFull =
          (currentExtent - AppSheetTokens.full).abs() <=
          AppSheetTokens.snapTolerance;
      if (isAtFull && allowedSnaps.contains(AppSheetTokens.half)) {
        final handledBySheet = sheetState?.collapseTo(AppSheetTokens.half);
        if (handledBySheet == true) {
          _logBackAction(
            tripUiState: tripUiState,
            action: 'collapse-full-to-half',
          );
          return;
        }
      }
      final isAtHalf =
          (currentExtent - AppSheetTokens.half).abs() <=
          AppSheetTokens.snapTolerance;
      if (tripUiState is NoActiveTrip &&
          isAtHalf &&
          allowedSnaps.contains(AppSheetTokens.peek)) {
        final handledBySheet = sheetState?.collapseTo(AppSheetTokens.peek);
        if (handledBySheet == true) {
          _logBackAction(
            tripUiState: tripUiState,
            action: 'collapse-half-to-peek',
          );
          return;
        }
      }
      final isAtPeek =
          (currentExtent - AppSheetTokens.peek).abs() <=
          AppSheetTokens.snapTolerance;
      if (tripUiState is NoActiveTrip && isAtPeek) {
        _logBackAction(tripUiState: tripUiState, action: 'exit-to-home');
        final controller = context.read<HomeUiEventController>();
        controller.handleExitToHome();
        final navigator = Navigator.of(context);
        if (navigator.canPop()) {
          navigator.pop();
        } else {
          log(
            'HomeMapView: exit requested but navigator cannot pop.',
            name: 'HomeMapView',
          );
        }
        return;
      }
    }

    if (tripUiState is RequestSubmittingState ||
        tripUiState is MatchingSearchingState) {
      _logBackAction(tripUiState: tripUiState, action: 'show-cancel-modal');
      onEvent(const SheetActionTriggered(actionId: 'show-cancel-modal'));
      return;
    }

    _logBackAction(
      tripUiState: tripUiState,
      action: 'delegate-controller',
    );
    onEvent(SheetDismissed(sheetId: 'home-sheet'));
  }

  void _handleMapTap(BuildContext context) {
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
    if (keyboardHeight <= 0) {
      log('HomeMapView: map tap ignored (keyboard not visible).',
          name: 'HomeMapView');
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();
    final sheetState = _sheetScaffoldKey.currentState as dynamic;
    final handled = sheetState?.collapseTo(AppSheetTokens.half);
    log(
      'HomeMapView: map tap dismissed keyboard, collapseToHalf=$handled.',
      name: 'HomeMapView',
    );
  }

  void _logBackAction({required TripUiState tripUiState, required String action}) {
    log(
      'HomeMapView: back action state=${tripUiState.name} action=$action',
      name: 'HomeMapView',
    );
  }

  void _logMapState(MapState mapState) {
    if (_lastMapState == mapState) {
      return;
    }
    log(
      'HomeMapView: map state updated (${mapState.summary()}).',
      name: 'HomeMapView',
    );
    _lastMapState = mapState;
  }

  Widget _buildTripSheetContent(
    BuildContext context,
    TripUiState tripUiState,
    Trip? activeTrip,
    HomeSearchState searchState,
    ValueChanged<UiEvent> onEvent,
    SheetModel sheet,
    SheetPresentation presentation,
  ) {
    final kind = _sheetBodyKind(tripUiState);
    final fallback = _buildMapStatusView(
      context,
      tripUiState.mapStatus,
      tripUiState.mapFailureReason,
      onEvent,
    );
    if (fallback != null && _shouldShowMapFallback(kind)) {
      return fallback;
    }
    final pickupFallbackLabel = _fallbackLocationLabel(
      context,
      activeTrip?.pickup ?? tripUiState.pickupPoint,
    );
    final destinationFallbackLabel = _fallbackLocationLabel(
      context,
      activeTrip?.dropoff ?? tripUiState.destinationPoint,
    );
    return _sheetBodyBuilder.build(
      context: context,
      kind: kind,
      tripUiState: tripUiState,
      presentation: presentation,
      onSearchFocus: () {
        (_sheetScaffoldKey.currentState as dynamic)
            ?.expandToFullOnSearchFocus();
      },
      onCompactSearchTap: () {
        (_sheetScaffoldKey.currentState as dynamic)
            ?.expandToNextAllowedSnap();
      },
      onExpandToFull: () {
        (_sheetScaffoldKey.currentState as dynamic)?.expandToNextAllowedSnap();
      },
      fields: SheetBodyFields(
        pickupQuery: searchState.pickupQuery.isNotEmpty
            ? searchState.pickupQuery
            : tripUiState.pickupLabel.isNotEmpty
            ? tripUiState.pickupLabel
            : pickupFallbackLabel,
        destinationQuery: searchState.destinationQuery.isNotEmpty
            ? searchState.destinationQuery
            : tripUiState.destinationLabel.isNotEmpty
            ? tripUiState.destinationLabel
            : destinationFallbackLabel,
        pickupSuggestions: _mapSuggestions(
          searchState.pickupSuggestions,
          isPickup: true,
        ),
        destinationSuggestions: _mapSuggestions(
          searchState.destinationSuggestions,
          isPickup: false,
        ),
        isPickupSuggestionsLoading: searchState.isPickupSuggestionsLoading,
        isDestinationSuggestionsLoading:
            searchState.isDestinationSuggestionsLoading,
        isPickupLabelResolving: searchState.isPickupLabelResolving,
        isDestinationLabelResolving: searchState.isDestinationLabelResolving,
        isPickupLocating: tripUiState.isPickupLocating,
        isPickupLocationFailed: tripUiState.isPickupLocationFailed,
        locationPermissionMessage:
            kind == SheetBodyKind.idlePrompt
                ? _locationPermissionPromptMessage(context)
                : null,
        showLocationPermissionAction:
            kind == SheetBodyKind.idlePrompt &&
            _shouldShowLocationPermissionAction(),
        locationPermissionOpensSettings:
            kind == SheetBodyKind.idlePrompt &&
            _locationPermissionOpensSettings(),
        isDestinationSearchOffline: searchState.isDestinationSearchOffline,
        isRequesting: tripUiState.isRequesting,
        isCancelling: tripUiState.isCancelling,
        recentLocations: _recentLocations,
        favoriteLocations: _favoriteLocations,
        tripTrackingData: TripTrackingSheetData(
          trip: activeTrip,
          driverProfile: tripUiState.driverProfile,
          vehicle: tripUiState.vehicle,
          driverDetailsStatus: tripUiState.driverDetailsStatus,
          canRequestExtension: tripUiState.canRequestExtension,
          isCancelling: tripUiState.isCancelling,
          cancelFailed: tripUiState.cancelFailed,
        ),
        tripPreviewData: tripUiState is TripPreviewState
            ? TripPreviewSheetData(
                pickupLabel: tripUiState.pickupLabel.isNotEmpty
                    ? tripUiState.pickupLabel
                    : pickupFallbackLabel,
                destinationLabel: tripUiState.destinationLabel.isNotEmpty
                    ? tripUiState.destinationLabel
                    : destinationFallbackLabel,
                estimate: tripUiState.previewEstimate,
                cancellationPolicy: tripUiState.previewCancellationPolicy,
                availableDriversCount: tripUiState.drivers.length,
                isMockData: tripUiState.isMockData,
                isEstimating: tripUiState.isEstimating,
                previewEstimateFailed: tripUiState.previewEstimateFailed,
                isOnline: tripUiState.mapStatus == TripUiMapStatus.ready,
              )
            : null,
      ),
      onEvent: onEvent,
    );
  }

  String _fallbackLocationLabel(BuildContext context, GeoPoint? point) {
    if (point == null) {
      return '';
    }
    return context.l10n.clientHomePinnedLocationLabel;
  }

  String? _locationPermissionPromptMessage(BuildContext context) {
    if (_locationPermissionCheckFailed) {
      return context.l10n.locationPermissionCheckFailed;
    }
    final status = _locationPermissionStatus;
    if (status == null || status.isGranted) {
      return null;
    }
    return context.l10n.locationEnableHintMessage;
  }

  bool _shouldShowLocationPermissionAction() {
    final status = _locationPermissionStatus;
    if (_locationPermissionCheckFailed) {
      return false;
    }
    return status != null && !status.isGranted;
  }

  bool _locationPermissionOpensSettings() {
    return _locationPermissionStatus?.isPermanentlyDenied ?? false;
  }

  SheetPresentation _presentationForExtent(double extent) {
    if ((extent - AppSheetTokens.full).abs() <= AppSheetTokens.snapTolerance) {
      return SheetPresentation.full;
    }
    if ((extent - AppSheetTokens.half).abs() <= AppSheetTokens.snapTolerance) {
      return SheetPresentation.half;
    }
    if ((extent - AppSheetTokens.peek).abs() <= AppSheetTokens.snapTolerance) {
      return SheetPresentation.peek;
    }
    return SheetPresentation.collapsed;
  }

  List<SheetSuggestion> _mapSuggestions(
    List<PlaceSearchResult> results, {
    required bool isPickup,
  }) {
    return results
        .map(
          (result) => SheetSuggestion(
            title: result.primaryText ?? result.label,
            subtitle: result.secondaryText,
            icon: Icons.place_outlined,
            event: SheetActionTriggered(
              actionId: isPickup
                  ? 'select-pickup-suggestion'
                  : 'select-destination-suggestion',
              metadata: {
                'id': result.id,
                'label': result.label,
                'latitude': result.latitude,
                'longitude': result.longitude,
              },
            ),
          ),
        )
        .toList();
  }

  Widget? _buildMapStatusView(
    BuildContext context,
    TripUiMapStatus mapStatus,
    MapAvailabilityReason? failureReason,
    ValueChanged<UiEvent> onEvent,
  ) {
    final l10n = context.l10n;
    switch (mapStatus) {
      case TripUiMapStatus.loading:
        return AppStateView(
          variant: AppStateViewVariant.loading,
          title: l10n.loadingMapTitle,
          message: l10n.loadingMapMessage,
        );
      case TripUiMapStatus.error:
        return AppStateView(
          variant: AppStateViewVariant.error,
          title: l10n.errorMapTitle,
          message: _mapErrorMessage(context, failureReason),
          action: AppButton(
            label: l10n.retryAction,
            onPressed: () => onEvent(const MapRetryTriggered()),
            variant: AppButtonVariant.secondary,
          ),
        );
      case TripUiMapStatus.empty:
        return AppStateView(
          variant: AppStateViewVariant.empty,
          title: l10n.emptyDriversTitle,
          message: l10n.emptyDriversMessage,
          action: AppButton(
            label: l10n.retryAction,
            onPressed: () => onEvent(const MapRetryTriggered()),
            variant: AppButtonVariant.secondary,
          ),
        );
      case TripUiMapStatus.ready:
        return null;
    }
  }

  SheetBodyKind _sheetBodyKind(TripUiState tripUiState) {
    return switch (tripUiState) {
      NoActiveTrip() => SheetBodyKind.idlePrompt,
      PickupSelectionState() => SheetBodyKind.pickupSelection,
      DestinationSelectionState() => SheetBodyKind.destinationSelection,
      TripPreviewState() => SheetBodyKind.tripPreview,
      RequestSubmittingState() ||
      MatchingSearchingState() ||
      MatchFailedState() ||
      CanceledState() ||
      DriverCanceledState() ||
      RecoveryRequiredState() => SheetBodyKind.requestingTrip,
      AssignedPendingState() ||
      DriverEnRouteState() ||
      ArrivedAtPickupState() ||
      InTripState() ||
      ArrivedDestinationState() ||
      FinalizationWindowState() => SheetBodyKind.activeTrip,
      CompletedReceiptState() => SheetBodyKind.receipt,
    };
  }

  bool _shouldShowMapFallback(SheetBodyKind kind) {
    return kind == SheetBodyKind.idlePrompt ||
        kind == SheetBodyKind.pickupSelection ||
        kind == SheetBodyKind.destinationSelection ||
        kind == SheetBodyKind.tripPreview;
  }

  String _mapErrorMessage(BuildContext context, MapAvailabilityReason? reason) {
    final l10n = context.l10n;
    switch (reason) {
      case MapAvailabilityReason.mapsDisabled:
        return l10n.mapDisabledMessage;
      case MapAvailabilityReason.mapsUnavailableWeb:
        return l10n.mapUnavailableWebMessage;
      case MapAvailabilityReason.missingApiKey:
        return l10n.mapMissingApiKeyMessage;
      case MapAvailabilityReason.platformUnavailable:
        return l10n.mapPlatformUnavailableMessage;
      case MapAvailabilityReason.platformError:
        return l10n.mapPlatformErrorMessage;
      case MapAvailabilityReason.unknown:
      case null:
        return l10n.mapUnavailableMessage;
    }
  }

  void _handleSnapChanged(double extent) {
    if (_sheetExtent == extent) {
      return;
    }
    setState(() {
      _sheetExtent = extent;
    });
  }

  double _resolveSheetExtent(List<double> snapPoints, double fallback) {
    if (snapPoints.isEmpty) {
      return fallback;
    }
    final sortedSnaps = List<double>.from(snapPoints)..sort();
    final target = _sheetExtent ?? fallback;
    return target.clamp(sortedSnaps.first, sortedSnaps.last).toDouble();
  }
}
