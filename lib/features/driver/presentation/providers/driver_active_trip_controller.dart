import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/domain/value_objects/money.dart';
import '../../../auth/application/providers/auth_domain_providers.dart';
import '../../../auth/domain/usecases/get_current_user_id.dart';
import '../../domain/entities/driver_location.dart';
import '../../application/providers/driver_domain_providers.dart';
import '../../domain/services/driver_location_sharing_coordinator.dart';
import '../../domain/usecases/get_driver_status_for_driver.dart';
import '../../domain/usecases/save_driver_status_for_driver.dart';
import '../../domain/entities/driver_status.dart';
import '../../../trips/domain/entities/trip.dart';
import '../../../trips/domain/entities/trip_cancellation_actor.dart';
import '../../../trips/domain/entities/trip_cancellation_quote.dart';
import '../../../trips/domain/entities/trip_route_estimate.dart';
import '../../../trips/domain/entities/trip_route_point.dart';
import '../../../trips/domain/entities/trip_path_point.dart';
import '../../../trips/domain/entities/trip_phase.dart';
import '../../../trips/domain/entities/trip_state.dart';
import '../../../trips/domain/entities/trip_extension_status.dart';
import '../../../trips/application/providers/trips_domain_providers.dart';
import '../../../trips/domain/services/trip_metering_tracker.dart';
import '../../../trips/domain/services/trip_path_recorder.dart';
import '../../../trips/domain/usecases/get_trip_route.dart';
import '../../../trips/domain/usecases/mark_arrived_destination.dart';
import '../../../trips/domain/usecases/mark_driver_arrived.dart';
import '../../../trips/domain/usecases/propose_trip_surcharge.dart';
import '../../../trips/domain/usecases/respond_trip_extension.dart';
import '../../../trips/domain/usecases/should_request_route_update.dart';
import '../../../trips/domain/usecases/start_trip.dart';
import '../../../trips/domain/usecases/can_driver_cancel_trip.dart';
import '../../../trips/domain/usecases/cancel_trip.dart';
import '../../../trips/domain/usecases/can_open_external_navigation.dart';
import '../../../trips/domain/usecases/derive_trip_phase.dart';
import '../../../trips/domain/usecases/open_trip_destination_navigation.dart';
import '../../../trips/domain/usecases/open_trip_pickup_navigation.dart';
import '../../../trips/domain/usecases/watch_active_trip_for_driver.dart';
import '../../domain/usecases/watch_driver_location.dart';

enum DriverActiveTripErrorType {
  missingDriverId,
  loadFailed,
  routeFailed,
  actionFailed,
  locationFailed,
}

class DriverActiveTripState {
  const DriverActiveTripState({
    required this.isLoading,
    required this.isActionLoading,
    required this.isNavigationLaunching,
    required this.isSurchargeSubmitting,
    required this.trip,
    required this.route,
    required this.driverLocation,
    required this.canCancelTrip,
    required this.canOpenExternalNavigation,
    this.errorType,
  });

  final bool isLoading;
  final bool isActionLoading;
  final bool isNavigationLaunching;
  final bool isSurchargeSubmitting;
  final Trip? trip;
  final TripRouteEstimate? route;
  final DriverLocation? driverLocation;
  final bool canCancelTrip;
  final bool canOpenExternalNavigation;
  final DriverActiveTripErrorType? errorType;

  DriverActiveTripState copyWith({
    bool? isLoading,
    bool? isActionLoading,
    bool? isNavigationLaunching,
    bool? isSurchargeSubmitting,
    Trip? trip,
    bool clearTrip = false,
    TripRouteEstimate? route,
    bool clearRoute = false,
    DriverLocation? driverLocation,
    bool clearDriverLocation = false,
    bool? canCancelTrip,
    bool? canOpenExternalNavigation,
    DriverActiveTripErrorType? errorType,
    bool clearError = false,
  }) {
    return DriverActiveTripState(
      isLoading: isLoading ?? this.isLoading,
      isActionLoading: isActionLoading ?? this.isActionLoading,
      isNavigationLaunching:
          isNavigationLaunching ?? this.isNavigationLaunching,
      isSurchargeSubmitting:
          isSurchargeSubmitting ?? this.isSurchargeSubmitting,
      trip: clearTrip ? null : trip ?? this.trip,
      route: clearRoute ? null : route ?? this.route,
      driverLocation: clearDriverLocation
          ? null
          : driverLocation ?? this.driverLocation,
      canCancelTrip: canCancelTrip ?? this.canCancelTrip,
      canOpenExternalNavigation:
          canOpenExternalNavigation ?? this.canOpenExternalNavigation,
      errorType: clearError ? null : errorType ?? this.errorType,
    );
  }

  factory DriverActiveTripState.initial() {
    return const DriverActiveTripState(
      isLoading: true,
      isActionLoading: false,
      isNavigationLaunching: false,
      isSurchargeSubmitting: false,
      trip: null,
      route: null,
      driverLocation: null,
      canCancelTrip: false,
      canOpenExternalNavigation: false,
    );
  }
}

class DriverActiveTripController extends StateNotifier<DriverActiveTripState>
    with WidgetsBindingObserver {
  DriverActiveTripController({
    required this.getCurrentUserId,
    required this.watchActiveTripForDriver,
    required this.watchDriverLocation,
    required this.getTripRoute,
    required this.shouldRequestRouteUpdate,
    required this.markDriverArrived,
    required this.markArrivedDestinationAction,
    required this.respondTripExtension,
    required this.startTrip,
    required this.proposeTripSurcharge,
    required this.tripMeteringTracker,
    required this.tripPathRecorder,
    required this.canDriverCancelTrip,
    required this.cancelTrip,
    required this.openTripPickupNavigation,
    required this.openTripDestinationNavigation,
    required this.deriveTripPhase,
    required this.getDriverStatusForDriver,
    required this.saveDriverStatusForDriver,
    required this.locationSharingCoordinator,
    CanOpenExternalNavigation? canOpenExternalNavigation,
  }) : canOpenExternalNavigation =
           canOpenExternalNavigation ?? const CanOpenExternalNavigation(),
       super(DriverActiveTripState.initial()) {
    WidgetsBinding.instance.addObserver(this);
    _subscribe();
  }

  final GetCurrentUserId getCurrentUserId;
  final WatchActiveTripForDriver watchActiveTripForDriver;
  final WatchDriverLocation watchDriverLocation;
  final GetTripRoute getTripRoute;
  final ShouldRequestRouteUpdate shouldRequestRouteUpdate;
  final MarkDriverArrived markDriverArrived;
  final MarkArrivedDestination markArrivedDestinationAction;
  final RespondTripExtension respondTripExtension;
  final StartTrip startTrip;
  final ProposeTripSurcharge proposeTripSurcharge;
  final TripMeteringTracker tripMeteringTracker;
  final TripPathRecorder tripPathRecorder;
  final CanDriverCancelTrip canDriverCancelTrip;
  final CancelTrip cancelTrip;
  final OpenTripPickupNavigation openTripPickupNavigation;
  final OpenTripDestinationNavigation openTripDestinationNavigation;
  final CanOpenExternalNavigation canOpenExternalNavigation;
  final DeriveTripPhase deriveTripPhase;
  final GetDriverStatusForDriver getDriverStatusForDriver;
  final SaveDriverStatusForDriver saveDriverStatusForDriver;
  final DriverLocationSharingCoordinator locationSharingCoordinator;

  StreamSubscription<Trip?>? _tripSubscription;
  StreamSubscription<DriverLocation?>? _locationSubscription;
  String? _driverId;
  TripRoutePoint? _lastRouteOrigin;
  String? _lastRouteTripId;
  DateTime? _lastRoutedAt;
  TripState? _lastSharedTripState;

  static const Duration _minRouteInterval = Duration(seconds: 20);
  static const double _minRouteDistanceMeters = 40;

  void _subscribe() {
    final driverId = getCurrentUserId();
    if (driverId == null) {
      developer.log(
        'Sem driverId para observar viagem ativa.',
        name: 'DriverActiveTripController',
      );
      state = state.copyWith(
        isLoading: false,
        errorType: DriverActiveTripErrorType.missingDriverId,
      );
      return;
    }
    _driverId = driverId;
    developer.log(
      'A observar viagem ativa do motorista $driverId.',
      name: 'DriverActiveTripController',
    );
    locationSharingCoordinator.setDriverContext(driverId).catchError((error) {
      developer.log(
        'Erro ao iniciar coordenação de localização: $error',
        name: 'DriverActiveTripController',
      );
      state = state.copyWith(
        errorType: DriverActiveTripErrorType.locationFailed,
      );
    });
    _tripSubscription?.cancel();
    _tripSubscription = watchActiveTripForDriver(driverId).listen(
      _handleTrip,
      onError: (error) {
        developer.log(
          'Erro ao observar viagem ativa: $error',
          name: 'DriverActiveTripController',
        );
        state = state.copyWith(
          isLoading: false,
          errorType: DriverActiveTripErrorType.loadFailed,
        );
      },
    );
    _locationSubscription?.cancel();
    _locationSubscription = watchDriverLocation(driverId).listen(
      _handleLocation,
      onError: (error) {
        developer.log(
          'Erro ao observar localização do motorista: $error',
          name: 'DriverActiveTripController',
        );
        state = state.copyWith(
          errorType: DriverActiveTripErrorType.locationFailed,
        );
      },
    );
  }

  void _handleTrip(Trip? trip) {
    var resolvedTrip = trip;
    if (resolvedTrip != null) {
      final phase = deriveTripPhase(resolvedTrip);
      final isDriverActivePhase =
          phase == TripPhase.inProgress ||
          phase == TripPhase.postTripPendingPayment;
      if (!isDriverActivePhase) {
        developer.log(
          'Viagem ${resolvedTrip.id} já não está ativa. Estado: ${resolvedTrip.state.name}.',
          name: 'DriverActiveTripController',
        );
        if (_shouldRestoreAvailability(resolvedTrip.state)) {
          _restoreDriverAvailability();
        }
        resolvedTrip = null;
      }
    }
    if (resolvedTrip == null) {
      _lastRouteTripId = null;
      _lastRouteOrigin = null;
      _lastRoutedAt = null;
      _lastSharedTripState = null;
      _syncLocationSharing(null);
      tripMeteringTracker.handleTripUpdate(trip: null, actorId: _driverId);
      tripPathRecorder.handleTripUpdate(trip: null);
      state = state.copyWith(
        isLoading: false,
        isSurchargeSubmitting: false,
        isNavigationLaunching: false,
        clearTrip: true,
        clearRoute: true,
        canCancelTrip: false,
        canOpenExternalNavigation: false,
        clearError: true,
      );
      return;
    }
    final isNewTrip = _lastRouteTripId != resolvedTrip.id;
    state = state.copyWith(
      isSurchargeSubmitting: false,
      isNavigationLaunching: false,
      trip: resolvedTrip,
      clearRoute: isNewTrip,
      canCancelTrip: canDriverCancelTrip(resolvedTrip.state),
      canOpenExternalNavigation: canOpenExternalNavigation(resolvedTrip.state),
      clearError: true,
    );
    if (_lastSharedTripState != resolvedTrip.state) {
      _lastSharedTripState = resolvedTrip.state;
      _syncLocationSharing(resolvedTrip);
    }
    tripMeteringTracker.handleTripUpdate(
      trip: resolvedTrip,
      actorId: _driverId,
    );
    tripPathRecorder.handleTripUpdate(trip: resolvedTrip);
    _refreshRoute(resolvedTrip, state.driverLocation);
  }

  void _handleLocation(DriverLocation? location) {
    state = state.copyWith(driverLocation: location, clearError: true);
    final trip = state.trip;
    if (trip != null) {
      if (location != null) {
        tripMeteringTracker.handleLocationUpdate(
          TripRoutePoint(
            latitude: location.latitude,
            longitude: location.longitude,
          ),
        );
        tripPathRecorder.handleLocationUpdate(
          TripPathPoint(
            latitude: location.latitude,
            longitude: location.longitude,
            timestamp: location.updatedAt ?? DateTime.now(),
          ),
        );
      } else {
        developer.log(
          'Localização do motorista indisponível para ${trip.id} '
          '(estado ${trip.state.name}).',
          name: 'DriverActiveTripController',
        );
      }
      _refreshRoute(trip, location);
    }
  }

  Future<void> _syncLocationSharing(Trip? trip) async {
    final driverId = _driverId;
    if (driverId == null) {
      return;
    }
    try {
      if (trip == null) {
        final status = await getDriverStatusForDriver(driverId);
        await locationSharingCoordinator.updateAvailability(
          status?.isAvailable ?? false,
        );
        await locationSharingCoordinator.updateTripState(null);
        return;
      }
      await locationSharingCoordinator.updateTripState(trip.state);
    } catch (error) {
      developer.log(
        'Erro ao sincronizar partilha de localização: $error',
        name: 'DriverActiveTripController',
      );
      state = state.copyWith(
        errorType: DriverActiveTripErrorType.locationFailed,
      );
    }
  }

  Future<void> _refreshRoute(Trip trip, DriverLocation? location) async {
    if (!_isInForeground()) {
      return;
    }
    if (location == null) {
      return;
    }
    final destination = _routeDestinationFor(trip);
    if (destination == null) {
      return;
    }
    final origin = TripRoutePoint(
      latitude: location.latitude,
      longitude: location.longitude,
    );
    if (_lastRouteTripId != trip.id) {
      _lastRoutedAt = null;
      _lastRouteOrigin = null;
    }
    final now = DateTime.now();
    final decision = shouldRequestRouteUpdate(
      now: now,
      lastRoutedAt: _lastRoutedAt,
      lastOrigin: _lastRouteOrigin,
      currentOrigin: origin,
      minInterval: _minRouteInterval,
      minDistanceMeters: _minRouteDistanceMeters,
    );
    if (!decision.shouldRequest) {
      developer.log(
        'Atualização de rota ignorada por throttling '
        '(tempo: ${_formatElapsed(decision.elapsed)}, '
        'distância: ${_formatDistance(decision.distanceMeters)}).',
        name: 'DriverActiveTripController',
      );
      return;
    }
    _lastRouteTripId = trip.id;
    _lastRouteOrigin = origin;
    _lastRoutedAt = now;
    final shouldToggleLoading = state.route == null;
    if (shouldToggleLoading) {
      state = state.copyWith(isLoading: true, clearError: true);
    } else {
      state = state.copyWith(clearError: true);
    }
    try {
      final route = await getTripRoute(
        origin: origin,
        destination: destination,
      );
      if (shouldToggleLoading) {
        state = state.copyWith(isLoading: false, route: route);
      } else {
        state = state.copyWith(route: route);
      }
    } catch (error) {
      developer.log(
        'Erro ao calcular rota para recolha: $error',
        name: 'DriverActiveTripController',
      );
      if (shouldToggleLoading) {
        state = state.copyWith(
          isLoading: false,
          clearRoute: true,
          errorType: DriverActiveTripErrorType.routeFailed,
        );
      } else {
        state = state.copyWith(
          errorType: DriverActiveTripErrorType.routeFailed,
        );
      }
    }
  }

  bool _isInForeground() {
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    return lifecycle == null || lifecycle == AppLifecycleState.resumed;
  }

  TripRoutePoint? _routeDestinationFor(Trip trip) {
    switch (trip.state) {
      case TripState.driverAccepted:
      case TripState.driverEnRoute:
        return TripRoutePoint(
          latitude: trip.pickup.latitude,
          longitude: trip.pickup.longitude,
        );
      case TripState.inTrip:
      case TripState.extensionWindow:
        return TripRoutePoint(
          latitude: trip.destination.latitude,
          longitude: trip.destination.longitude,
        );
      case TripState.driverArrived:
      case TripState.arrivedDestination:
      case TripState.requested:
      case TripState.driverAssignedWaitingAcceptance:
      case TripState.driverDeclined:
      case TripState.completed:
      case TripState.chargeApplied:
      case TripState.noDriversAvailable:
      case TripState.cancelledByClient:
      case TripState.cancelledByDriver:
      case TripState.noShow:
        return null;
    }
  }

  String _formatElapsed(Duration? elapsed) {
    if (elapsed == null) {
      return 'sem histórico';
    }
    return '${elapsed.inSeconds}s';
  }

  String _formatDistance(double? distanceMeters) {
    if (distanceMeters == null) {
      return 'indisponível';
    }
    return '${distanceMeters.toStringAsFixed(1)}m';
  }

  Future<void> markArrived() async {
    final trip = state.trip;
    final driverId = _driverId;
    if (trip == null ||
        driverId == null ||
        trip.state != TripState.driverEnRoute) {
      return;
    }
    developer.log(
      'Motorista a marcar chegada na viagem ${trip.id}.',
      name: 'DriverActiveTripController',
    );
    state = state.copyWith(isActionLoading: true, clearError: true);
    try {
      await markDriverArrived(tripId: trip.id, driverId: driverId);
      state = state.copyWith(isActionLoading: false);
    } catch (error) {
      developer.log(
        'Erro ao marcar chegada: $error',
        name: 'DriverActiveTripController',
      );
      state = state.copyWith(
        isActionLoading: false,
        errorType: DriverActiveTripErrorType.actionFailed,
      );
    }
  }

  Future<void> beginTrip() async {
    final trip = state.trip;
    final driverId = _driverId;
    if (trip == null ||
        driverId == null ||
        trip.state != TripState.driverArrived) {
      return;
    }
    developer.log(
      'Motorista a iniciar viagem ${trip.id}.',
      name: 'DriverActiveTripController',
    );
    state = state.copyWith(isActionLoading: true, clearError: true);
    try {
      await startTrip(tripId: trip.id, driverId: driverId);
      state = state.copyWith(isActionLoading: false);
    } catch (error) {
      developer.log(
        'Erro ao iniciar viagem: $error',
        name: 'DriverActiveTripController',
      );
      state = state.copyWith(
        isActionLoading: false,
        errorType: DriverActiveTripErrorType.actionFailed,
      );
    }
  }

  Future<void> markArrivedDestination() async {
    final trip = state.trip;
    final driverId = _driverId;
    if (trip == null || driverId == null || trip.state != TripState.inTrip) {
      return;
    }
    developer.log(
      'Motorista a marcar chegada ao destino na viagem ${trip.id}.',
      name: 'DriverActiveTripController',
    );
    state = state.copyWith(isActionLoading: true, clearError: true);
    try {
      await markArrivedDestinationAction(tripId: trip.id, driverId: driverId);
      state = state.copyWith(isActionLoading: false);
    } catch (error) {
      developer.log(
        'Erro ao marcar chegada ao destino: $error',
        name: 'DriverActiveTripController',
      );
      state = state.copyWith(
        isActionLoading: false,
        errorType: DriverActiveTripErrorType.actionFailed,
      );
    }
  }

  Future<void> respondToExtension({required bool isAccepted}) async {
    final trip = state.trip;
    final driverId = _driverId;
    if (trip == null ||
        driverId == null ||
        trip.state != TripState.extensionWindow ||
        trip.extensionRequest.status != TripExtensionStatus.requested) {
      return;
    }
    developer.log(
      'Motorista a responder ao pedido de extensão na viagem ${trip.id}.',
      name: 'DriverActiveTripController',
    );
    state = state.copyWith(isActionLoading: true, clearError: true);
    try {
      await respondTripExtension(
        trip: trip,
        driverId: driverId,
        isAccepted: isAccepted,
      );
      state = state.copyWith(isActionLoading: false);
    } catch (error) {
      developer.log(
        'Erro ao responder ao pedido de extensão: $error',
        name: 'DriverActiveTripController',
      );
      state = state.copyWith(
        isActionLoading: false,
        errorType: DriverActiveTripErrorType.actionFailed,
      );
    }
  }

  Future<void> cancelActiveTrip({required String reason}) async {
    final trip = state.trip;
    final driverId = _driverId;
    if (trip == null || driverId == null || state.isActionLoading) {
      return;
    }
    if (!canDriverCancelTrip(trip.state)) {
      developer.log(
        'Cancelamento bloqueado no estado ${trip.state} para a viagem ${trip.id}.',
        name: 'DriverActiveTripController',
      );
      return;
    }
    developer.log(
      'Motorista a cancelar viagem ${trip.id}.',
      name: 'DriverActiveTripController',
    );
    state = state.copyWith(isActionLoading: true, clearError: true);
    try {
      await cancelTrip(
        tripId: trip.id,
        actor: TripCancellationActor.driver,
        quote: const TripCancellationQuote.driver(),
        reason: reason,
      );
      await saveDriverStatusForDriver(
        driverId,
        const DriverStatus(isAvailable: true),
      );
      await locationSharingCoordinator.updateAvailability(true);
      state = state.copyWith(isActionLoading: false);
    } catch (error) {
      developer.log(
        'Erro ao cancelar viagem ${trip.id}: $error',
        name: 'DriverActiveTripController',
      );
      state = state.copyWith(
        isActionLoading: false,
        errorType: DriverActiveTripErrorType.actionFailed,
      );
    }
  }

  Future<void> proposeSurcharge({
    required int amountMinor,
    required String reason,
  }) async {
    final trip = state.trip;
    final driverId = _driverId;
    if (trip == null || driverId == null || state.isSurchargeSubmitting) {
      return;
    }
    developer.log(
      'Motorista a propor sobretaxa na viagem ${trip.id}.',
      name: 'DriverActiveTripController',
    );
    state = state.copyWith(isSurchargeSubmitting: true, clearError: true);
    try {
      await proposeTripSurcharge(
        trip: trip,
        driverId: driverId,
        amount: Money(
          amountMinor: amountMinor,
          currency: trip.pricingSnapshot.base.currency,
        ),
        reason: reason,
      );
      state = state.copyWith(isSurchargeSubmitting: false);
    } catch (error) {
      developer.log(
        'Erro ao propor sobretaxa ${trip.id}: $error',
        name: 'DriverActiveTripController',
      );
      state = state.copyWith(
        isSurchargeSubmitting: false,
        errorType: DriverActiveTripErrorType.actionFailed,
      );
    }
  }

  Future<void> openPickupNavigation() async {
    final trip = state.trip;
    if (trip == null ||
        state.isNavigationLaunching ||
        !state.canOpenExternalNavigation) {
      return;
    }
    final isInTrip = trip.state == TripState.inTrip;
    developer.log(
      isInTrip
          ? 'A abrir navegação externa para destino na viagem ${trip.id}.'
          : 'A abrir navegação externa para recolha na viagem ${trip.id}.',
      name: 'DriverActiveTripController',
    );
    state = state.copyWith(isNavigationLaunching: true, clearError: true);
    try {
      final launched = isInTrip
          ? await openTripDestinationNavigation(trip: trip)
          : await openTripPickupNavigation(trip: trip);
      if (!launched) {
        developer.log(
          'Sem navegação externa disponível para a viagem ${trip.id}.',
          name: 'DriverActiveTripController',
        );
        state = state.copyWith(
          isNavigationLaunching: false,
          errorType: DriverActiveTripErrorType.actionFailed,
        );
        return;
      }
      state = state.copyWith(isNavigationLaunching: false);
    } catch (error) {
      developer.log(
        'Erro ao abrir navegação externa: $error',
        name: 'DriverActiveTripController',
      );
      state = state.copyWith(
        isNavigationLaunching: false,
        errorType: DriverActiveTripErrorType.actionFailed,
      );
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      developer.log(
        'App resumed. A retomar listeners de viagem ativa do motorista.',
        name: 'DriverActiveTripController',
      );
      _subscribe();
      return;
    }
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      developer.log(
        'App em background. A desligar listeners de viagem ativa do motorista.',
        name: 'DriverActiveTripController',
      );
      _tripSubscription?.cancel();
      _tripSubscription = null;
      _locationSubscription?.cancel();
      _locationSubscription = null;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _tripSubscription?.cancel();
    _locationSubscription?.cancel();
    tripMeteringTracker.dispose();
    tripPathRecorder.dispose();
    super.dispose();
  }

  bool _shouldRestoreAvailability(TripState state) {
    return state == TripState.cancelledByClient ||
        state == TripState.cancelledByDriver ||
        state == TripState.noShow ||
        state == TripState.completed ||
        state == TripState.chargeApplied;
  }

  Future<void> _restoreDriverAvailability() async {
    final driverId = _driverId;
    if (driverId == null) {
      return;
    }
    try {
      await saveDriverStatusForDriver(
        driverId,
        const DriverStatus(isAvailable: true),
      );
      await locationSharingCoordinator.updateAvailability(true);
    } catch (error) {
      developer.log(
        'Erro ao restaurar disponibilidade do motorista: $error',
        name: 'DriverActiveTripController',
      );
    }
  }
}

final driverActiveTripControllerProvider =
    StateNotifierProvider.autoDispose<
      DriverActiveTripController,
      DriverActiveTripState
    >((
      ref,
    ) {
      return DriverActiveTripController(
        getCurrentUserId: ref.watch(getCurrentUserIdProvider),
        watchActiveTripForDriver: ref.watch(watchActiveTripForDriverProvider),
        watchDriverLocation: ref.watch(watchDriverLocationProvider),
        getTripRoute: ref.watch(getTripRouteProvider),
        shouldRequestRouteUpdate: ref.watch(shouldRequestRouteUpdateProvider),
        markDriverArrived: ref.watch(markDriverArrivedProvider),
        markArrivedDestinationAction: ref.watch(markArrivedDestinationProvider),
        respondTripExtension: ref.watch(respondTripExtensionProvider),
        startTrip: ref.watch(startTripProvider),
        proposeTripSurcharge: ref.watch(proposeTripSurchargeProvider),
        tripMeteringTracker: ref.watch(tripMeteringTrackerProvider),
        tripPathRecorder: ref.watch(tripPathRecorderProvider),
        canDriverCancelTrip: ref.watch(canDriverCancelTripProvider),
        cancelTrip: ref.watch(cancelTripProvider),
        openTripPickupNavigation: ref.watch(openTripPickupNavigationProvider),
        openTripDestinationNavigation: ref.watch(
          openTripDestinationNavigationProvider,
        ),
        canOpenExternalNavigation: ref.watch(canOpenExternalNavigationProvider),
        getDriverStatusForDriver: ref.watch(getDriverStatusForDriverProvider),
        saveDriverStatusForDriver: ref.watch(saveDriverStatusForDriverProvider),
        locationSharingCoordinator: ref.watch(
          driverLocationSharingCoordinatorProvider,
        ),
        deriveTripPhase: ref.watch(deriveTripPhaseProvider),
      );
    });
