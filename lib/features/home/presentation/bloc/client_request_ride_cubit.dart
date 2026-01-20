import 'dart:async';
import 'dart:developer';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/config/app_config.dart';
import '../../../../app/home/controller/home_trip_controller.dart';
import '../../../fleet/domain/entities/vehicle.dart';
import '../../domain/entities/trip_preview.dart';
import '../../domain/use_cases/build_trip_preview.dart';
import '../../../fleet/domain/use_cases/fetch_vehicle.dart';
import '../../../map/domain/entities/driver_location.dart';
import '../../../map/domain/entities/map_availability_reason.dart';
import '../../../map/domain/use_cases/get_map_availability.dart';
import '../../../map/domain/use_cases/load_available_drivers.dart';
import '../../../profiles/domain/entities/user_profile.dart';
import '../../../profiles/domain/use_cases/fetch_user_profile.dart';
import '../../../trips/domain/entities/geo_point.dart';
import '../../../trips/domain/entities/trip.dart';
import '../../../trips/domain/entities/trip_status.dart';
import '../../../trips/domain/use_cases/assign_driver.dart';
import '../../../trips/domain/use_cases/cancel_trip_by_client.dart';
import '../../../trips/domain/use_cases/can_request_extension.dart';
import '../../../trips/domain/use_cases/create_immediate_trip_request.dart';
import '../../../trips/domain/use_cases/request_trip_extension.dart';
import '../../../trips/domain/use_cases/trip_cancellation_exceptions.dart';
import '../../../trips/domain/use_cases/watch_trip.dart';
import '../../../trips/domain/repositories/trips_repository.dart';
import '../models/driver_details_status.dart';

class ClientRequestRideState {
  const ClientRequestRideState({
    required this.mapStatus,
    required this.requestStatus,
    this.failureReason,
    this.drivers = const [],
    this.activeTrip,
    this.clientId,
    this.isRequesting = false,
    this.driverProfile,
    this.vehicle,
    this.driverDetailsStatus = DriverDetailsStatus.idle,
    this.requestFailureReason = ClientRequestFailureReason.none,
    this.canRequestExtension = false,
    this.isCancelling = false,
    this.cancelFailed = false,
    this.pickupPoint,
    this.destinationPoint,
    this.previewRoute,
    this.previewEstimate,
    this.previewCancellationPolicy,
    this.isEstimating = false,
    this.isMockData = false,
  });

  final ClientRequestMapStatus mapStatus;
  final ClientRequestStatus requestStatus;
  final MapAvailabilityReason? failureReason;
  final List<DriverLocation> drivers;
  final Trip? activeTrip;
  final String? clientId;
  final bool isRequesting;
  final UserProfile? driverProfile;
  final Vehicle? vehicle;
  final DriverDetailsStatus driverDetailsStatus;
  final ClientRequestFailureReason requestFailureReason;
  final bool canRequestExtension;
  final bool isCancelling;
  final bool cancelFailed;
  final GeoPoint? pickupPoint;
  final GeoPoint? destinationPoint;
  final HomeTripRoute? previewRoute;
  final HomeTripEstimate? previewEstimate;
  final HomeTripCancellationPolicy? previewCancellationPolicy;
  final bool isEstimating;
  final bool isMockData;

  ClientRequestRideState copyWith({
    ClientRequestMapStatus? mapStatus,
    ClientRequestStatus? requestStatus,
    MapAvailabilityReason? failureReason,
    List<DriverLocation>? drivers,
    Trip? activeTrip,
    String? clientId,
    bool? isRequesting,
    UserProfile? driverProfile,
    Vehicle? vehicle,
    DriverDetailsStatus? driverDetailsStatus,
    ClientRequestFailureReason? requestFailureReason,
    bool? canRequestExtension,
    bool? isCancelling,
    bool? cancelFailed,
    GeoPoint? pickupPoint,
    GeoPoint? destinationPoint,
    HomeTripRoute? previewRoute,
    HomeTripEstimate? previewEstimate,
    HomeTripCancellationPolicy? previewCancellationPolicy,
    bool? isEstimating,
    bool? isMockData,
    bool clearPickupPoint = false,
    bool clearDestinationPoint = false,
    bool clearPreviewRoute = false,
    bool clearPreviewEstimate = false,
    bool clearPreviewCancellationPolicy = false,
  }) {
    return ClientRequestRideState(
      mapStatus: mapStatus ?? this.mapStatus,
      requestStatus: requestStatus ?? this.requestStatus,
      failureReason: failureReason ?? this.failureReason,
      drivers: drivers ?? this.drivers,
      activeTrip: activeTrip ?? this.activeTrip,
      clientId: clientId ?? this.clientId,
      isRequesting: isRequesting ?? this.isRequesting,
      driverProfile: driverProfile ?? this.driverProfile,
      vehicle: vehicle ?? this.vehicle,
      driverDetailsStatus: driverDetailsStatus ?? this.driverDetailsStatus,
      requestFailureReason: requestFailureReason ?? this.requestFailureReason,
      canRequestExtension: canRequestExtension ?? this.canRequestExtension,
      isCancelling: isCancelling ?? this.isCancelling,
      cancelFailed: cancelFailed ?? this.cancelFailed,
      pickupPoint: clearPickupPoint ? null : (pickupPoint ?? this.pickupPoint),
      destinationPoint: clearDestinationPoint
          ? null
          : (destinationPoint ?? this.destinationPoint),
      previewRoute:
          clearPreviewRoute ? null : (previewRoute ?? this.previewRoute),
      previewEstimate: clearPreviewEstimate
          ? null
          : (previewEstimate ?? this.previewEstimate),
      previewCancellationPolicy:
          clearPreviewCancellationPolicy
              ? null
              : (previewCancellationPolicy ?? this.previewCancellationPolicy),
      isEstimating: isEstimating ?? this.isEstimating,
      isMockData: isMockData ?? this.isMockData,
    );
  }
}

class ClientRequestRideCubit extends Cubit<ClientRequestRideState> {
  ClientRequestRideCubit({
    required GetMapAvailabilityUseCase getMapAvailabilityUseCase,
    required LoadAvailableDriversUseCase loadAvailableDriversUseCase,
    required CreateImmediateTripRequestUseCase
    createImmediateTripRequestUseCase,
    required AssignDriverUseCase assignDriverUseCase,
    required CancelTripByClientUseCase cancelTripByClientUseCase,
    required WatchTripUseCase watchTripUseCase,
    required FetchUserProfileUseCase fetchUserProfileUseCase,
    required FetchVehicleUseCase fetchVehicleUseCase,
    required CanRequestExtensionUseCase canRequestExtensionUseCase,
    required RequestTripExtensionUseCase requestTripExtensionUseCase,
    required TripsRepository tripsRepository,
    required BuildTripPreviewUseCase buildTripPreviewUseCase,
    required CancellationPolicyService cancellationPolicyService,
    required AppConfig appConfig,
  }) : _getMapAvailabilityUseCase = getMapAvailabilityUseCase,
       _loadAvailableDriversUseCase = loadAvailableDriversUseCase,
       _createImmediateTripRequestUseCase = createImmediateTripRequestUseCase,
       _assignDriverUseCase = assignDriverUseCase,
       _cancelTripByClientUseCase = cancelTripByClientUseCase,
       _watchTripUseCase = watchTripUseCase,
       _fetchUserProfileUseCase = fetchUserProfileUseCase,
       _fetchVehicleUseCase = fetchVehicleUseCase,
       _canRequestExtensionUseCase = canRequestExtensionUseCase,
       _requestTripExtensionUseCase = requestTripExtensionUseCase,
       _tripsRepository = tripsRepository,
       _buildTripPreviewUseCase = buildTripPreviewUseCase,
       _cancellationPolicyService = cancellationPolicyService,
       _appConfig = appConfig,
       super(
         ClientRequestRideState(
           mapStatus: ClientRequestMapStatus.loading,
           requestStatus: ClientRequestStatus.idle,
           isMockData: appConfig.useMockData,
         ),
       );

  final GetMapAvailabilityUseCase _getMapAvailabilityUseCase;
  final LoadAvailableDriversUseCase _loadAvailableDriversUseCase;
  final CreateImmediateTripRequestUseCase _createImmediateTripRequestUseCase;
  final AssignDriverUseCase _assignDriverUseCase;
  final CancelTripByClientUseCase _cancelTripByClientUseCase;
  final WatchTripUseCase _watchTripUseCase;
  final FetchUserProfileUseCase _fetchUserProfileUseCase;
  final FetchVehicleUseCase _fetchVehicleUseCase;
  final CanRequestExtensionUseCase _canRequestExtensionUseCase;
  final RequestTripExtensionUseCase _requestTripExtensionUseCase;
  final TripsRepository _tripsRepository;
  final BuildTripPreviewUseCase _buildTripPreviewUseCase;
  final CancellationPolicyService _cancellationPolicyService;
  final AppConfig _appConfig;
  StreamSubscription<Trip>? _tripSubscription;
  int _previewSequence = 0;
  Future<HomeTripCancellationPolicy?>? _policyLoadFuture;

  /// Hydrates the cubit from server state if an active trip exists.
  /// Returns the hydrated trip or null if none found.
  Future<Trip?> hydrateActiveTrip() async {
    final clientId = state.clientId;
    if (clientId == null) {
      return null;
    }

    try {
      final trips = await _tripsRepository.fetchTrips();
      final active = trips
          .where(
            (trip) =>
                trip.riderId == clientId && !_isTerminalStatus(trip.status),
          )
          .toList();
      if (active.isEmpty) {
        return null;
      }
      active.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      final trip = active.first;

      emit(
        state.copyWith(
          activeTrip: trip,
          requestStatus: _statusForTrip(trip.status),
          isRequesting: false,
          isCancelling: false,
          cancelFailed: false,
          driverDetailsStatus: DriverDetailsStatus.loading,
        ),
      );

      await _watchTrip(trip.id);
      _loadDriverDetails(trip);
      return trip;
    } catch (error, stackTrace) {
      log(
        'ClientRequestRideCubit: hydrateActiveTrip failed.',
        name: 'ClientRequestRideCubit',
        error: error,
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  bool _isTerminalStatus(TripStatus status) {
    return status == TripStatus.finalized ||
        status == TripStatus.charged ||
        status == TripStatus.cancelledByClient ||
        status == TripStatus.cancelledByDriver ||
        status == TripStatus.noShow ||
        status == TripStatus.declined;
  }

  Future<void> load({required String clientId}) async {
    log(
      'ClientRequestRideCubit: loading map state.',
      name: 'ClientRequestRideCubit',
    );
    emit(
      state.copyWith(
        mapStatus: ClientRequestMapStatus.loading,
        requestStatus: ClientRequestStatus.idle,
        clientId: clientId,
        failureReason: null,
        activeTrip: null,
        isRequesting: false,
        driverProfile: null,
        vehicle: null,
        driverDetailsStatus: DriverDetailsStatus.idle,
        requestFailureReason: ClientRequestFailureReason.none,
        isCancelling: false,
        cancelFailed: false,
        clearPickupPoint: true,
        clearDestinationPoint: true,
        clearPreviewRoute: true,
        clearPreviewEstimate: true,
        isEstimating: false,
      ),
    );
    await _loadMapAndDrivers();
  }

  Future<void> reloadDrivers() async {
    log(
      'ClientRequestRideCubit: reloading drivers.',
      name: 'ClientRequestRideCubit',
    );
    emit(state.copyWith(mapStatus: ClientRequestMapStatus.loading));
    await _loadMapAndDrivers();
  }

  Future<void> _loadMapAndDrivers() async {
    try {
      final availability = await _getMapAvailabilityUseCase.call();
      if (!availability.isAvailable) {
        log(
          'ClientRequestRideCubit: map unavailable.',
          name: 'ClientRequestRideCubit',
        );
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
        log(
          'ClientRequestRideCubit: no drivers available.',
          name: 'ClientRequestRideCubit',
        );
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
      emit(state.copyWith(mapStatus: ClientRequestMapStatus.error));
    }
  }

  Future<void> requestRide() async {
    final clientId = state.clientId;
    if (clientId == null || state.isRequesting) {
      return;
    }
    log(
      'ClientRequestRideCubit: requesting ride for clientId=$clientId.',
      name: 'ClientRequestRideCubit',
    );
    emit(
      state.copyWith(
        isRequesting: true,
        requestStatus: ClientRequestStatus.requesting,
      ),
    );
    try {
      final pickup = state.pickupPoint;
      final destination = state.destinationPoint;
      if (pickup == null || destination == null) {
        log(
          'ClientRequestRideCubit: cannot request trip - missing locations.',
          name: 'ClientRequestRideCubit',
        );
        emit(
          state.copyWith(
            isRequesting: false,
            requestStatus: ClientRequestStatus.idle,
            requestFailureReason: ClientRequestFailureReason.unknown,
          ),
        );
        return;
      }
      final trip = await _createImmediateTripRequestUseCase.execute(
        CreateImmediateTripRequest(
          clientId: clientId,
          pickup: pickup,
          destination: destination,
        ),
      );
      log(
        'ClientRequestRideCubit: trip created tripId=${trip.id}.',
        name: 'ClientRequestRideCubit',
      );
      emit(
        state.copyWith(
          activeTrip: trip,
          requestStatus: ClientRequestStatus.searching,
          requestFailureReason: ClientRequestFailureReason.none,
        ),
      );
      final assigned = await _assignDriverUseCase.execute(trip.id);
      log(
        'ClientRequestRideCubit: driver assigned tripId=${assigned.id}.',
        name: 'ClientRequestRideCubit',
      );
      emit(
        state.copyWith(
          activeTrip: assigned,
          requestStatus: ClientRequestStatus.assigned,
          isRequesting: false,
          requestFailureReason: ClientRequestFailureReason.none,
        ),
      );
      await _loadDriverDetails(assigned);
      await _watchTrip(assigned.id);
    } on TripRequestBlockedException {
      emit(
        state.copyWith(
          requestStatus: ClientRequestStatus.failed,
          isRequesting: false,
          requestFailureReason: ClientRequestFailureReason.debtLimit,
        ),
      );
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
          requestFailureReason: ClientRequestFailureReason.unknown,
        ),
      );
    }
  }

  void updatePickupPoint(GeoPoint point) {
    log(
      'ClientRequestRideCubit: pickup point updated '
      'lat=${point.latitude} lng=${point.longitude}.',
      name: 'ClientRequestRideCubit',
    );
    emit(state.copyWith(pickupPoint: point));
    unawaited(_refreshPreviewData());
  }

  void updateDestinationPoint(GeoPoint point) {
    log(
      'ClientRequestRideCubit: destination point updated '
      'lat=${point.latitude} lng=${point.longitude}.',
      name: 'ClientRequestRideCubit',
    );
    emit(state.copyWith(destinationPoint: point));
    unawaited(_refreshPreviewData());
  }

  void prepareTripPreview() {
    if (state.isEstimating) {
      return;
    }
    log(
      'ClientRequestRideCubit: preparing trip preview data.',
      name: 'ClientRequestRideCubit',
    );
    unawaited(_refreshPreviewData());
  }

  Future<void> _refreshPreviewData() async {
    final pickup = state.pickupPoint;
    final destination = state.destinationPoint;
    if (pickup == null || destination == null) {
      emit(
        state.copyWith(
          clearPreviewRoute: true,
          clearPreviewEstimate: true,
          isEstimating: false,
        ),
      );
      return;
    }

    final sequence = ++_previewSequence;
    log(
      'ClientRequestRideCubit: refreshing preview route and estimate '
      'sequence=$sequence.',
      name: 'ClientRequestRideCubit',
    );
    emit(
      state.copyWith(
        isEstimating: true,
        clearPreviewRoute: true,
        clearPreviewEstimate: true,
      ),
    );
    final policyFuture = _loadCancellationPolicyIfNeeded();

    try {
      final result = await _buildTripPreviewUseCase.execute(
        BuildTripPreviewRequest(pickup: pickup, destination: destination),
      );
      if (sequence != _previewSequence) {
        log(
          'ClientRequestRideCubit: dropping stale preview response '
          'sequence=$sequence current=$_previewSequence.',
          name: 'ClientRequestRideCubit',
        );
        return;
      }

      await policyFuture;

      emit(
        state.copyWith(
          previewRoute: result.route,
          previewEstimate: result.estimate,
          isEstimating: false,
          isMockData: _appConfig.useMockData,
        ),
      );
    } catch (error, stackTrace) {
      log(
        'ClientRequestRideCubit: preview estimate failed.',
        name: 'ClientRequestRideCubit',
        error: error,
        stackTrace: stackTrace,
      );
      await policyFuture;
      if (sequence != _previewSequence) {
        return;
      }
      emit(state.copyWith(isEstimating: false));
    }
  }

  Future<HomeTripCancellationPolicy?> _loadCancellationPolicyIfNeeded() async {
    if (state.previewCancellationPolicy != null) {
      return state.previewCancellationPolicy;
    }
    final existing = _policyLoadFuture;
    if (existing != null) {
      return existing;
    }
    _policyLoadFuture = _cancellationPolicyService
        .fetchPolicy()
        .then((policy) {
          log(
            'ClientRequestRideCubit: cancellation policy loaded for preview.',
            name: 'ClientRequestRideCubit',
          );
          emit(state.copyWith(previewCancellationPolicy: policy));
          return policy;
        })
        .catchError((error, stackTrace) {
          log(
            'ClientRequestRideCubit: cancellation policy load failed.',
            name: 'ClientRequestRideCubit',
            error: error,
            stackTrace: stackTrace,
          );
          return null;
        })
        .whenComplete(() {
          _policyLoadFuture = null;
        });
    return _policyLoadFuture!;
  }

  Future<void> resetRequest() async {
    log(
      'ClientRequestRideCubit: resetting request state.',
      name: 'ClientRequestRideCubit',
    );
    await _tripSubscription?.cancel();
    emit(
      state.copyWith(
        requestStatus: ClientRequestStatus.idle,
        activeTrip: null,
        isRequesting: false,
        driverProfile: null,
        vehicle: null,
        driverDetailsStatus: DriverDetailsStatus.idle,
        requestFailureReason: ClientRequestFailureReason.none,
        canRequestExtension: false,
        isCancelling: false,
        cancelFailed: false,
        clearPickupPoint: true,
        clearDestinationPoint: true,
        clearPreviewRoute: true,
        clearPreviewEstimate: true,
        isEstimating: false,
      ),
    );
  }

  void clearPreviewSelection() {
    log(
      'ClientRequestRideCubit: clearing preview selection.',
      name: 'ClientRequestRideCubit',
    );
    emit(
      state.copyWith(
        clearPickupPoint: true,
        clearDestinationPoint: true,
        clearPreviewRoute: true,
        clearPreviewEstimate: true,
        isEstimating: false,
      ),
    );
  }

  Future<void> requestExtension() async {
    final trip = state.activeTrip;
    if (trip == null || !state.canRequestExtension) {
      return;
    }
    log(
      'ClientRequestRideCubit: requesting extension tripId=${trip.id}.',
      name: 'ClientRequestRideCubit',
    );
    try {
      await _requestTripExtensionUseCase.execute(trip.id);
    } catch (error, stackTrace) {
      log(
        'ClientRequestRideCubit: extension request failed.',
        name: 'ClientRequestRideCubit',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  Future<void> cancelTrip() async {
    final trip = state.activeTrip;
    if (trip == null || state.isCancelling) {
      return;
    }
    emit(state.copyWith(isCancelling: true, cancelFailed: false));
    try {
      await _cancelTripByClientUseCase.execute(trip.id);
      emit(state.copyWith(isCancelling: false, cancelFailed: false));
    } on TripCancellationNotAllowedException {
      emit(state.copyWith(isCancelling: false, cancelFailed: true));
    } catch (error, stackTrace) {
      log(
        'ClientRequestRideCubit: cancellation failed.',
        name: 'ClientRequestRideCubit',
        error: error,
        stackTrace: stackTrace,
      );
      emit(state.copyWith(isCancelling: false, cancelFailed: true));
    }
  }

  Future<void> reloadDriverDetails() async {
    final trip = state.activeTrip;
    if (trip == null) {
      return;
    }
    await _loadDriverDetails(trip, forceRefresh: true);
  }

  Future<void> _loadDriverDetails(
    Trip trip, {
    bool forceRefresh = false,
  }) async {
    final driverId = trip.driverId;
    if (driverId == null) {
      emit(
        state.copyWith(
          driverProfile: null,
          vehicle: null,
          driverDetailsStatus: DriverDetailsStatus.idle,
        ),
      );
      return;
    }
    if (!forceRefresh &&
        state.driverDetailsStatus == DriverDetailsStatus.ready &&
        state.driverProfile?.id == driverId &&
        state.vehicle?.id == trip.vehicleId) {
      return;
    }
    log(
      'ClientRequestRideCubit: loading driver details for tripId=${trip.id}.',
      name: 'ClientRequestRideCubit',
    );
    emit(
      state.copyWith(
        driverDetailsStatus: DriverDetailsStatus.loading,
        driverProfile: null,
        vehicle: null,
      ),
    );
    try {
      final driverProfile = await _fetchUserProfileUseCase.execute(driverId);
      Vehicle? vehicle;
      if (trip.vehicleId != null) {
        vehicle = await _fetchVehicleUseCase.execute(trip.vehicleId!);
      }
      emit(
        state.copyWith(
          driverProfile: driverProfile,
          vehicle: vehicle,
          driverDetailsStatus: DriverDetailsStatus.ready,
        ),
      );
    } catch (error, stackTrace) {
      log(
        'ClientRequestRideCubit: driver details load failed.',
        name: 'ClientRequestRideCubit',
        error: error,
        stackTrace: stackTrace,
      );
      emit(state.copyWith(driverDetailsStatus: DriverDetailsStatus.error));
    }
  }

  Future<void> _watchTrip(String tripId) async {
    await _tripSubscription?.cancel();
    _tripSubscription = _watchTripUseCase
        .execute(tripId)
        .listen(
          (trip) {
            final nextStatus = _statusForTrip(trip.status);
            emit(
              state.copyWith(
                activeTrip: trip,
                requestStatus: nextStatus,
                canRequestExtension: _canRequestExtensionUseCase.execute(trip),
                cancelFailed: false,
                isCancelling: false,
              ),
            );
            _loadDriverDetails(trip);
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
      case TripStatus.cancelledByClient:
        return ClientRequestStatus.cancelledByClient;
      case TripStatus.cancelledByDriver:
        return ClientRequestStatus.cancelledByDriver;
      case TripStatus.noShow:
        return ClientRequestStatus.noShow;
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
  noShow,
  cancelledByClient,
  cancelledByDriver,
  failed,
}

enum ClientRequestFailureReason { none, debtLimit, unknown }
