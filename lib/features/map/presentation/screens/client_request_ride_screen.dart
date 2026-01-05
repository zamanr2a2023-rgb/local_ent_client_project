import 'dart:async';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../app/l10n/app_localizations_ext.dart';
import '../../../../app/l10n/number_formatters.dart';
import '../../../../app/theme/spacing.dart';
import '../../../../app/widgets/app_button.dart';
import '../../../../app/widgets/app_card.dart';
import '../../../../app/widgets/app_state_view.dart';
import '../../../auth/presentation/bloc/session_bloc.dart';
import '../../../auth/presentation/bloc/session_state.dart';
import '../../domain/entities/map_availability_reason.dart';
import '../../domain/entities/driver_location.dart';
import '../../domain/use_cases/get_map_availability.dart';
import '../../domain/use_cases/load_available_drivers.dart';
import '../../../../app/di/injection.dart';
import '../../../trips/domain/entities/geo_point.dart';
import '../../../trips/domain/entities/trip.dart';
import '../../../trips/domain/entities/trip_status.dart';
import '../../../trips/domain/use_cases/assign_driver.dart';
import '../../../trips/domain/use_cases/create_immediate_trip_request.dart';
import '../../../trips/domain/use_cases/watch_trip.dart';
import '../widgets/map_surface.dart';

class ClientRequestRideScreen extends StatelessWidget {
  const ClientRequestRideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ClientRequestRideCubit(
        getMapAvailabilityUseCase: serviceLocator<GetMapAvailabilityUseCase>(),
        loadAvailableDriversUseCase:
            serviceLocator<LoadAvailableDriversUseCase>(),
        createImmediateTripRequestUseCase:
            serviceLocator<CreateImmediateTripRequestUseCase>(),
        assignDriverUseCase: serviceLocator<AssignDriverUseCase>(),
        watchTripUseCase: serviceLocator<WatchTripUseCase>(),
      ),
      child: const _ClientRequestRideView(),
    );
  }
}

class _ClientRequestRideView extends StatefulWidget {
  const _ClientRequestRideView();

  @override
  State<_ClientRequestRideView> createState() => _ClientRequestRideViewState();
}

class _ClientRequestRideViewState extends State<_ClientRequestRideView> {
  static const CameraPosition _defaultCamera = CameraPosition(
    target: LatLng(38.7223, -9.1393),
    zoom: 12,
  );

  @override
  void initState() {
    super.initState();
    final sessionState = context.read<SessionBloc>().state;
    if (sessionState is SessionAuthenticated) {
      context
          .read<ClientRequestRideCubit>()
          .load(clientId: sessionState.profile.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ClientRequestRideCubit, ClientRequestRideState>(
      builder: (context, state) {
        final markers = state.drivers
            .map(
              (driver) => Marker(
                markerId: MarkerId(driver.id),
                position: LatLng(driver.latitude, driver.longitude),
                infoWindow: InfoWindow(title: driver.name),
              ),
            )
            .toSet();
        final routePreview = _buildRoutePreview(context, state.activeTrip);

        return MapSurface(
          cameraPosition: _defaultCamera,
          markers: markers,
          mapAvailable: state.mapStatus != ClientRequestMapStatus.error,
          routePreview: routePreview,
          overlayTitle: _overlayTitle(context, state),
          overlayCollapsedMessage: _overlayMessage(context, state),
          overlayExpandedContent: _overlayContent(context, state),
        );
      },
    );
  }

  String _overlayTitle(
    BuildContext context,
    ClientRequestRideState state,
  ) {
    final l10n = context.l10n;
    switch (state.requestStatus) {
      case ClientRequestStatus.requesting:
      case ClientRequestStatus.searching:
        return l10n.clientRequestingRideTitle;
      case ClientRequestStatus.assigned:
        return l10n.clientDriverAssignedTitle;
      case ClientRequestStatus.accepted:
        return l10n.clientDriverAcceptedTitle;
      case ClientRequestStatus.notAttended:
        return l10n.clientNotAttendedTitle;
      case ClientRequestStatus.failed:
        return l10n.clientRequestFailedTitle;
      case ClientRequestStatus.idle:
        break;
    }
    switch (state.mapStatus) {
      case ClientRequestMapStatus.loading:
        return l10n.loadingMapTitle;
      case ClientRequestMapStatus.error:
        return l10n.errorMapTitle;
      case ClientRequestMapStatus.empty:
        return l10n.emptyDriversTitle;
      case ClientRequestMapStatus.ready:
        return l10n.clientRideReadyTitle;
    }
  }

  String _overlayMessage(
    BuildContext context,
    ClientRequestRideState state,
  ) {
    final l10n = context.l10n;
    switch (state.requestStatus) {
      case ClientRequestStatus.requesting:
      case ClientRequestStatus.searching:
        return l10n.clientRequestingRideMessage;
      case ClientRequestStatus.assigned:
        return l10n.clientDriverAssignedMessage;
      case ClientRequestStatus.accepted:
        return l10n.clientDriverAcceptedMessage;
      case ClientRequestStatus.notAttended:
        return l10n.clientNotAttendedMessage;
      case ClientRequestStatus.failed:
        return l10n.clientRequestFailedMessage;
      case ClientRequestStatus.idle:
        break;
    }
    switch (state.mapStatus) {
      case ClientRequestMapStatus.loading:
        return l10n.loadingMapMessage;
      case ClientRequestMapStatus.error:
        return _mapErrorMessage(context, state.failureReason);
      case ClientRequestMapStatus.empty:
        return l10n.emptyDriversMessage;
      case ClientRequestMapStatus.ready:
        return l10n.clientDriversAvailableCount(state.drivers.length);
    }
  }

  Widget _overlayContent(
    BuildContext context,
    ClientRequestRideState state,
  ) {
    final l10n = context.l10n;
    switch (state.requestStatus) {
      case ClientRequestStatus.requesting:
      case ClientRequestStatus.searching:
        return AppStateView(
          variant: AppStateViewVariant.loading,
          title: l10n.clientRequestingRideTitle,
          message: l10n.clientRequestingRideMessage,
        );
      case ClientRequestStatus.assigned:
        return _TripSummaryCard(
          title: l10n.clientDriverAssignedTitle,
          message: l10n.clientDriverAssignedMessage,
          trip: state.activeTrip,
        );
      case ClientRequestStatus.accepted:
        return _TripSummaryCard(
          title: l10n.clientDriverAcceptedTitle,
          message: l10n.clientDriverAcceptedMessage,
          trip: state.activeTrip,
        );
      case ClientRequestStatus.notAttended:
        return AppStateView(
          variant: AppStateViewVariant.empty,
          title: l10n.clientNotAttendedTitle,
          message: l10n.clientNotAttendedMessage,
          action: AppButton(
            label: l10n.retryAction,
            onPressed: () =>
                context.read<ClientRequestRideCubit>().resetRequest(),
            variant: AppButtonVariant.secondary,
          ),
        );
      case ClientRequestStatus.failed:
        return AppStateView(
          variant: AppStateViewVariant.error,
          title: l10n.clientRequestFailedTitle,
          message: l10n.clientRequestFailedMessage,
          action: AppButton(
            label: l10n.retryAction,
            onPressed: () =>
                context.read<ClientRequestRideCubit>().resetRequest(),
            variant: AppButtonVariant.secondary,
          ),
        );
      case ClientRequestStatus.idle:
        break;
    }
    switch (state.mapStatus) {
      case ClientRequestMapStatus.loading:
        return AppStateView(
          variant: AppStateViewVariant.loading,
          title: l10n.loadingMapTitle,
          message: l10n.loadingMapMessage,
        );
      case ClientRequestMapStatus.error:
        return AppStateView(
          variant: AppStateViewVariant.error,
          title: l10n.errorMapTitle,
          message: _mapErrorMessage(context, state.failureReason),
          action: AppButton(
            label: l10n.retryAction,
            onPressed: () =>
                context.read<ClientRequestRideCubit>().reloadDrivers(),
            variant: AppButtonVariant.secondary,
          ),
        );
      case ClientRequestMapStatus.empty:
        return AppStateView(
          variant: AppStateViewVariant.empty,
          title: l10n.emptyDriversTitle,
          message: l10n.emptyDriversMessage,
          action: AppButton(
            label: l10n.retryAction,
            onPressed: () =>
                context.read<ClientRequestRideCubit>().reloadDrivers(),
            variant: AppButtonVariant.secondary,
          ),
        );
      case ClientRequestMapStatus.ready:
        return Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.clientRideReadyTitle,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                l10n.clientRideReadyMessage,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.md),
              AppButton(
                label: l10n.ctaRequestRide,
                onPressed: state.isRequesting
                    ? null
                    : () =>
                        context.read<ClientRequestRideCubit>().requestRide(),
                isFullWidth: true,
                isLoading: state.isRequesting,
              ),
            ],
          ),
        );
    }
  }

  MapSurfaceRoutePreview _buildRoutePreview(
    BuildContext context,
    Trip? activeTrip,
  ) {
    final l10n = context.l10n;
    final pickup = activeTrip?.pickup ?? _defaultPickup;
    final destination = activeTrip?.dropoff ?? _defaultDestination;
    return MapSurfaceRoutePreview(
      pickupTitle: l10n.pickupLabel,
      pickupValue: _formatCoordinateLabel(context, pickup),
      destinationTitle: l10n.destinationLabel,
      destinationValue: _formatCoordinateLabel(context, destination),
      etaTitle: l10n.tripEtaLabel,
      etaValue: l10n.durationMinutesValue(12),
      pathPoints: const [
        Offset(0.1, 0.2),
        Offset(0.35, 0.35),
        Offset(0.6, 0.5),
        Offset(0.85, 0.75),
      ],
    );
  }

  String _mapErrorMessage(
    BuildContext context,
    MapAvailabilityReason? reason,
  ) {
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
}

class ClientRequestRideState {
  const ClientRequestRideState({
    required this.mapStatus,
    required this.requestStatus,
    this.failureReason,
    this.drivers = const [],
    this.activeTrip,
    this.clientId,
    this.isRequesting = false,
  });

  final ClientRequestMapStatus mapStatus;
  final ClientRequestStatus requestStatus;
  final MapAvailabilityReason? failureReason;
  final List<DriverLocation> drivers;
  final Trip? activeTrip;
  final String? clientId;
  final bool isRequesting;

  ClientRequestRideState copyWith({
    ClientRequestMapStatus? mapStatus,
    ClientRequestStatus? requestStatus,
    MapAvailabilityReason? failureReason,
    List<DriverLocation>? drivers,
    Trip? activeTrip,
    String? clientId,
    bool? isRequesting,
  }) {
    return ClientRequestRideState(
      mapStatus: mapStatus ?? this.mapStatus,
      requestStatus: requestStatus ?? this.requestStatus,
      failureReason: failureReason ?? this.failureReason,
      drivers: drivers ?? this.drivers,
      activeTrip: activeTrip ?? this.activeTrip,
      clientId: clientId ?? this.clientId,
      isRequesting: isRequesting ?? this.isRequesting,
    );
  }
}

class ClientRequestRideCubit extends Cubit<ClientRequestRideState> {
  ClientRequestRideCubit({
    required GetMapAvailabilityUseCase getMapAvailabilityUseCase,
    required LoadAvailableDriversUseCase loadAvailableDriversUseCase,
    required CreateImmediateTripRequestUseCase createImmediateTripRequestUseCase,
    required AssignDriverUseCase assignDriverUseCase,
    required WatchTripUseCase watchTripUseCase,
  })  : _getMapAvailabilityUseCase = getMapAvailabilityUseCase,
        _loadAvailableDriversUseCase = loadAvailableDriversUseCase,
        _createImmediateTripRequestUseCase = createImmediateTripRequestUseCase,
        _assignDriverUseCase = assignDriverUseCase,
        _watchTripUseCase = watchTripUseCase,
        super(
          const ClientRequestRideState(
            mapStatus: ClientRequestMapStatus.loading,
            requestStatus: ClientRequestStatus.idle,
          ),
        );

  final GetMapAvailabilityUseCase _getMapAvailabilityUseCase;
  final LoadAvailableDriversUseCase _loadAvailableDriversUseCase;
  final CreateImmediateTripRequestUseCase _createImmediateTripRequestUseCase;
  final AssignDriverUseCase _assignDriverUseCase;
  final WatchTripUseCase _watchTripUseCase;
  StreamSubscription<Trip>? _tripSubscription;

  Future<void> load({required String clientId}) async {
    log('ClientRequestRideCubit: loading map state.',
        name: 'ClientRequestRideCubit');
    emit(
      state.copyWith(
        mapStatus: ClientRequestMapStatus.loading,
        requestStatus: ClientRequestStatus.idle,
        clientId: clientId,
        failureReason: null,
        activeTrip: null,
        isRequesting: false,
      ),
    );
    await _loadMapAndDrivers();
  }

  Future<void> reloadDrivers() async {
    log('ClientRequestRideCubit: reloading drivers.',
        name: 'ClientRequestRideCubit');
    emit(state.copyWith(mapStatus: ClientRequestMapStatus.loading));
    await _loadMapAndDrivers();
  }

  Future<void> _loadMapAndDrivers() async {
    try {
      final availability = await _getMapAvailabilityUseCase.call();
      if (!availability.isAvailable) {
        log('ClientRequestRideCubit: map unavailable.',
            name: 'ClientRequestRideCubit');
        emit(
          state.copyWith(
            mapStatus: ClientRequestMapStatus.error,
            failureReason: availability.reason,
          ),
        );
        return;
      }
      final drivers = await _loadAvailableDriversUseCase.call();
      if (drivers.isEmpty) {
        log('ClientRequestRideCubit: no drivers available.',
            name: 'ClientRequestRideCubit');
        emit(
          state.copyWith(
            mapStatus: ClientRequestMapStatus.empty,
            drivers: const [],
          ),
        );
        return;
      }
      emit(
        state.copyWith(
          mapStatus: ClientRequestMapStatus.ready,
          drivers: drivers,
        ),
      );
    } catch (error, stackTrace) {
      log(
        'ClientRequestRideCubit: failed to load.',
        name: 'ClientRequestRideCubit',
        error: error,
        stackTrace: stackTrace,
      );
      emit(
        state.copyWith(mapStatus: ClientRequestMapStatus.error),
      );
    }
  }

  Future<void> requestRide() async {
    final clientId = state.clientId;
    if (clientId == null || state.isRequesting) {
      return;
    }
    log('ClientRequestRideCubit: requesting ride for clientId=$clientId.',
        name: 'ClientRequestRideCubit');
    emit(
      state.copyWith(
        isRequesting: true,
        requestStatus: ClientRequestStatus.requesting,
      ),
    );
    try {
      final trip = await _createImmediateTripRequestUseCase.execute(
        CreateImmediateTripRequest(
          clientId: clientId,
          pickup: _defaultPickup,
          destination: _defaultDestination,
        ),
      );
      log('ClientRequestRideCubit: trip created tripId=${trip.id}.',
          name: 'ClientRequestRideCubit');
      emit(
        state.copyWith(
          activeTrip: trip,
          requestStatus: ClientRequestStatus.searching,
        ),
      );
      final assigned = await _assignDriverUseCase.execute(trip.id);
      log('ClientRequestRideCubit: driver assigned tripId=${assigned.id}.',
          name: 'ClientRequestRideCubit');
      emit(
        state.copyWith(
          activeTrip: assigned,
          requestStatus: ClientRequestStatus.assigned,
          isRequesting: false,
        ),
      );
      await _watchTrip(assigned.id);
    } catch (error, stackTrace) {
      log(
        'ClientRequestRideCubit: failed to request ride.',
        name: 'ClientRequestRideCubit',
        error: error,
        stackTrace: stackTrace,
      );
      emit(
        state.copyWith(
          requestStatus: ClientRequestStatus.failed,
          isRequesting: false,
        ),
      );
    }
  }

  Future<void> resetRequest() async {
    log('ClientRequestRideCubit: resetting request state.',
        name: 'ClientRequestRideCubit');
    await _tripSubscription?.cancel();
    emit(
      state.copyWith(
        requestStatus: ClientRequestStatus.idle,
        activeTrip: null,
        isRequesting: false,
      ),
    );
  }

  Future<void> _watchTrip(String tripId) async {
    await _tripSubscription?.cancel();
    _tripSubscription = _watchTripUseCase.execute(tripId).listen(
      (trip) {
        final nextStatus = _statusForTrip(trip.status);
        emit(
          state.copyWith(
            activeTrip: trip,
            requestStatus: nextStatus,
          ),
        );
      },
      onError: (error, stackTrace) {
        log(
          'ClientRequestRideCubit: trip watch failed.',
          name: 'ClientRequestRideCubit',
          error: error,
          stackTrace: stackTrace,
        );
        emit(state.copyWith(requestStatus: ClientRequestStatus.failed));
      },
    );
  }

  ClientRequestStatus _statusForTrip(TripStatus status) {
    switch (status) {
      case TripStatus.requested:
        return ClientRequestStatus.searching;
      case TripStatus.assigned:
        return ClientRequestStatus.assigned;
      case TripStatus.accepted:
      case TripStatus.enRoute:
      case TripStatus.arrived:
      case TripStatus.inTrip:
      case TripStatus.atDestination:
      case TripStatus.extensionWindow:
      case TripStatus.finalized:
      case TripStatus.charged:
        return ClientRequestStatus.accepted;
      case TripStatus.declined:
        return ClientRequestStatus.notAttended;
    }
  }

  @override
  Future<void> close() async {
    await _tripSubscription?.cancel();
    return super.close();
  }
}

enum ClientRequestMapStatus { loading, error, empty, ready }

enum ClientRequestStatus {
  idle,
  requesting,
  searching,
  assigned,
  accepted,
  notAttended,
  failed,
}

const GeoPoint _defaultPickup =
    GeoPoint(latitude: 38.7223, longitude: -9.1393);
const GeoPoint _defaultDestination =
    GeoPoint(latitude: 38.7369, longitude: -9.1427);

String _formatCoordinateLabel(BuildContext context, GeoPoint point) {
  final latitude = formatDecimal(context, point.latitude, 4);
  final longitude = formatDecimal(context, point.longitude, 4);
  return '$latitude, $longitude';
}

class _TripSummaryCard extends StatelessWidget {
  const _TripSummaryCard({
    required this.title,
    required this.message,
    required this.trip,
  });

  final String title;
  final String message;
  final Trip? trip;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final pickup = trip?.pickup ?? _defaultPickup;
    final destination = trip?.dropoff ?? _defaultDestination;

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          Text(message, style: textTheme.bodyMedium),
          const SizedBox(height: AppSpacing.md),
          _TripSummaryRow(
            label: l10n.pickupLabel,
            value: _formatCoordinateLabel(context, pickup),
          ),
          const SizedBox(height: AppSpacing.sm),
          _TripSummaryRow(
            label: l10n.destinationLabel,
            value: _formatCoordinateLabel(context, destination),
          ),
        ],
      ),
    );
  }
}

class _TripSummaryRow extends StatelessWidget {
  const _TripSummaryRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 120,
          child: Text(label, style: textTheme.bodySmall),
        ),
        Expanded(
          child: Text(value, style: textTheme.bodyMedium),
        ),
      ],
    );
  }
}
