import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/application/providers/auth_domain_providers.dart';
import '../../../auth/domain/usecases/get_current_user_id.dart';
import '../../../auth/domain/usecases/watch_auth_status.dart';
import '../../../trips/domain/entities/trip.dart';
import '../../../trips/domain/entities/trip_route_estimate.dart';
import '../../../trips/domain/entities/trip_route_point.dart';
import '../../../trips/application/providers/trips_domain_providers.dart';
import '../../../trips/domain/usecases/accept_assigned_trip.dart';
import '../../../trips/domain/usecases/decline_assigned_trip.dart';
import '../../../trips/domain/usecases/get_trip_route.dart';
import '../../../trips/domain/usecases/is_assignment_window_open.dart';
import '../../../trips/domain/usecases/watch_incoming_trip_for_driver.dart';
import '../../../../core/time/clock.dart';
import '../../../../core/time/providers/clock_provider.dart';

enum DriverIncomingRequestErrorType {
  missingDriverId,
  loadFailed,
  routeFailed,
  actionFailed,
  requestExpired,
}

class DriverIncomingRequestState {
  const DriverIncomingRequestState({
    required this.isLoading,
    required this.isActionLoading,
    required this.trip,
    required this.route,
    this.errorType,
  });

  final bool isLoading;
  final bool isActionLoading;
  final Trip? trip;
  final TripRouteEstimate? route;
  final DriverIncomingRequestErrorType? errorType;

  DriverIncomingRequestState copyWith({
    bool? isLoading,
    bool? isActionLoading,
    Trip? trip,
    bool clearTrip = false,
    TripRouteEstimate? route,
    bool clearRoute = false,
    DriverIncomingRequestErrorType? errorType,
    bool clearError = false,
  }) {
    return DriverIncomingRequestState(
      isLoading: isLoading ?? this.isLoading,
      isActionLoading: isActionLoading ?? this.isActionLoading,
      trip: clearTrip ? null : trip ?? this.trip,
      route: clearRoute ? null : route ?? this.route,
      errorType: clearError ? null : errorType ?? this.errorType,
    );
  }

  factory DriverIncomingRequestState.initial() {
    return const DriverIncomingRequestState(
      isLoading: true,
      isActionLoading: false,
      trip: null,
      route: null,
    );
  }
}

class DriverIncomingRequestController
    extends StateNotifier<DriverIncomingRequestState> {
  DriverIncomingRequestController({
    required this.getCurrentUserId,
    required this.watchAuthStatus,
    required this.watchIncomingTripForDriver,
    required this.getTripRoute,
    required this.acceptAssignedTrip,
    required this.declineAssignedTrip,
    required this.isAssignmentWindowOpen,
    Clock? clock,
  }) : clock = clock ?? SystemClock(),
       super(DriverIncomingRequestState.initial()) {
    _listenToAuthChanges();
  }

  final GetCurrentUserId getCurrentUserId;
  final WatchAuthStatus watchAuthStatus;
  final WatchIncomingTripForDriver watchIncomingTripForDriver;
  final GetTripRoute getTripRoute;
  final AcceptAssignedTrip acceptAssignedTrip;
  final DeclineAssignedTrip declineAssignedTrip;
  final IsAssignmentWindowOpen isAssignmentWindowOpen;
  final Clock clock;

  StreamSubscription<Trip?>? _subscription;
  StreamSubscription? _authSubscription;
  String? _driverId;

  void _listenToAuthChanges() {
    _authSubscription?.cancel();
    _authSubscription = watchAuthStatus().listen(
      (status) {
        _handleAuthStatus();
      },
      onError: (error) {
        developer.log(
          'Erro ao observar estado de autenticação: $error',
          name: 'DriverIncomingRequestController',
        );
        state = state.copyWith(
          isLoading: false,
          errorType: DriverIncomingRequestErrorType.loadFailed,
        );
      },
    );
    _handleAuthStatus();
  }

  void _handleAuthStatus() {
    final driverId = getCurrentUserId();
    if (driverId == null) {
      if (_driverId == null && _subscription == null) {
        developer.log(
          'Sem driverId para subscrever pedidos.',
          name: 'DriverIncomingRequestController',
        );
      }
      _driverId = null;
      _subscription?.cancel();
      _subscription = null;
      state = state.copyWith(
        isLoading: false,
        clearTrip: true,
        clearRoute: true,
        errorType: DriverIncomingRequestErrorType.missingDriverId,
      );
      return;
    }
    if (_driverId == driverId && _subscription != null) {
      return;
    }
    _driverId = driverId;
    developer.log(
      'A subscrever pedidos de viagem para $driverId.',
      name: 'DriverIncomingRequestController',
    );
    _subscription?.cancel();
    _subscription = watchIncomingTripForDriver(driverId).listen(
      (trip) {
        _handleTrip(trip);
      },
      onError: (error) {
        developer.log(
          'Erro ao observar pedidos: $error',
          name: 'DriverIncomingRequestController',
        );
        state = state.copyWith(
          isLoading: false,
          errorType: DriverIncomingRequestErrorType.loadFailed,
        );
      },
    );
  }

  Future<void> _handleTrip(Trip? trip) async {
    if (trip == null) {
      state = state.copyWith(
        isLoading: false,
        clearTrip: true,
        clearRoute: true,
        clearError: true,
      );
      return;
    }
    state = state.copyWith(
      isLoading: true,
      trip: trip,
      clearRoute: true,
      clearError: true,
    );
    if (!_isInForeground()) {
      state = state.copyWith(
        isLoading: false,
        trip: trip,
        clearRoute: true,
        clearError: true,
      );
      return;
    }
    try {
      final route = await getTripRoute(
        origin: TripRoutePoint(
          latitude: trip.pickup.latitude,
          longitude: trip.pickup.longitude,
        ),
        destination: TripRoutePoint(
          latitude: trip.destination.latitude,
          longitude: trip.destination.longitude,
        ),
      );
      state = state.copyWith(
        isLoading: false,
        trip: trip,
        route: route,
      );
    } catch (error) {
      developer.log(
        'Erro ao estimar rota: $error',
        name: 'DriverIncomingRequestController',
      );
      state = state.copyWith(
        isLoading: false,
        trip: trip,
        clearRoute: true,
        errorType: DriverIncomingRequestErrorType.routeFailed,
      );
    }
  }

  bool _isInForeground() {
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    return lifecycle == null || lifecycle == AppLifecycleState.resumed;
  }

  Future<void> accept() async {
    final trip = state.trip;
    final driverId = _driverId;
    if (trip == null || driverId == null) {
      return;
    }
    if (!isAssignmentWindowOpen(trip: trip, now: clock.now())) {
      developer.log(
        'Pedido expirado para a viagem ${trip.id}.',
        name: 'DriverIncomingRequestController',
      );
      state = state.copyWith(
        isActionLoading: false,
        clearTrip: true,
        clearRoute: true,
        errorType: DriverIncomingRequestErrorType.requestExpired,
      );
      return;
    }
    developer.log(
      'Motorista a aceitar viagem ${trip.id}.',
      name: 'DriverIncomingRequestController',
    );
    state = state.copyWith(isActionLoading: true, clearError: true);
    try {
      await acceptAssignedTrip(tripId: trip.id, driverId: driverId);
      state = state.copyWith(isActionLoading: false);
    } catch (error) {
      developer.log(
        'Erro ao aceitar viagem: $error',
        name: 'DriverIncomingRequestController',
      );
      state = state.copyWith(
        isActionLoading: false,
        errorType: DriverIncomingRequestErrorType.actionFailed,
      );
    }
  }

  Future<void> decline() async {
    final trip = state.trip;
    final driverId = _driverId;
    if (trip == null || driverId == null) {
      return;
    }
    developer.log(
      'Motorista a recusar viagem ${trip.id}.',
      name: 'DriverIncomingRequestController',
    );
    state = state.copyWith(isActionLoading: true, clearError: true);
    try {
      await declineAssignedTrip(
        trip: trip,
        driverId: driverId,
        reason: 'driver_declined',
      );
      state = state.copyWith(isActionLoading: false);
    } catch (error) {
      developer.log(
        'Erro ao recusar viagem: $error',
        name: 'DriverIncomingRequestController',
      );
      state = state.copyWith(
        isActionLoading: false,
        errorType: DriverIncomingRequestErrorType.actionFailed,
      );
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _authSubscription?.cancel();
    super.dispose();
  }
}

final driverIncomingRequestControllerProvider =
    StateNotifierProvider<
      DriverIncomingRequestController,
      DriverIncomingRequestState
    >((ref) {
      return DriverIncomingRequestController(
        getCurrentUserId: ref.watch(getCurrentUserIdProvider),
        watchAuthStatus: ref.watch(watchAuthStatusProvider),
        watchIncomingTripForDriver: ref.watch(
          watchIncomingTripForDriverProvider,
        ),
        getTripRoute: ref.watch(getTripRouteProvider),
        acceptAssignedTrip: ref.watch(acceptAssignedTripProvider),
        declineAssignedTrip: ref.watch(declineAssignedTripProvider),
        isAssignmentWindowOpen: ref.watch(isAssignmentWindowOpenProvider),
        clock: ref.watch(clockProvider),
      );
    });
