import 'dart:async';
import 'dart:developer';

import '../../../core/services/connectivity_service.dart';
import '../../../features/location/domain/entities/device_location.dart';
import '../../../features/location/domain/entities/place_search_result.dart';
import '../../../features/trips/domain/entities/geo_point.dart';
import '../../../features/trips/domain/entities/trip.dart';
import '../../../features/trips/domain/entities/trip_status.dart';
import 'trip_ui_state.dart';

abstract class LocationService {
  Stream<DeviceLocation> watchDeviceLocation();
}

abstract class PlacesService {
  Future<List<PlaceSearchResult>> searchPlaces({
    required String query,
    required String locale,
  });

  /// Get cached search results for a query, or null if not cached.
  List<PlaceSearchResult>? getCachedResults(String query);
}

abstract class GeocodeService {
  Future<String?> reverseGeocode({
    required GeoPoint point,
    required String locale,
  });
}

abstract class RoutingService {
  Future<HomeTripRoute> buildRoute({
    required GeoPoint pickup,
    required GeoPoint destination,
  });
}

abstract class EstimatesService {
  Future<HomeTripEstimate> estimate({
    required GeoPoint pickup,
    required GeoPoint destination,
    HomeTripRoute? route,
  });
}

abstract class TripService {
  Future<Trip> requestTrip({
    required String clientId,
    required GeoPoint pickup,
    required GeoPoint destination,
    HomeTripRoute? route,
    HomeTripEstimate? estimate,
  });

  Stream<Trip> watchTrip(String tripId);

  Future<void> cancelTrip(String tripId);
}

abstract class CancellationPolicyService {
  Future<HomeTripCancellationPolicy> fetchPolicy();
}

sealed class HomeTripEvent {
  const HomeTripEvent();
}

final class HomeTripStarted extends HomeTripEvent {
  const HomeTripStarted({required this.locale, required this.clientId});

  final String locale;
  final String clientId;
}

final class PickupQueryChanged extends HomeTripEvent {
  const PickupQueryChanged(this.query);

  final String query;
}

final class DestinationQueryChanged extends HomeTripEvent {
  const DestinationQueryChanged(this.query);

  final String query;
}

final class PickupSuggestionSelected extends HomeTripEvent {
  const PickupSuggestionSelected(this.suggestion);

  final PlaceSearchResult suggestion;
}

final class DestinationSuggestionSelected extends HomeTripEvent {
  const DestinationSuggestionSelected(this.suggestion);

  final PlaceSearchResult suggestion;
}

final class PickupPinUpdated extends HomeTripEvent {
  const PickupPinUpdated(this.point);

  final GeoPoint point;
}

final class DestinationPinUpdated extends HomeTripEvent {
  const DestinationPinUpdated(this.point);

  final GeoPoint point;
}

final class ConfirmPickupPressed extends HomeTripEvent {
  const ConfirmPickupPressed();
}

final class ConfirmDestinationPressed extends HomeTripEvent {
  const ConfirmDestinationPressed();
}

final class RequestTripPressed extends HomeTripEvent {
  const RequestTripPressed();
}

final class CancelTripPressed extends HomeTripEvent {
  const CancelTripPressed();
}

final class BannerDismissed extends HomeTripEvent {
  const BannerDismissed(this.bannerId);

  final String bannerId;
}

enum HomeTripBannerKind {
  location,
  places,
  geocode,
  routing,
  estimate,
  tripRequest,
  tripCancellation,
  cancellationPolicy,
  tripUpdates,
  offline,
  recovery,
}

class HomeTripBanner {
  const HomeTripBanner({required this.id, required this.kind});

  final String id;
  final HomeTripBannerKind kind;
}

class HomeTripRoute {
  const HomeTripRoute({
    required this.points,
    required this.distanceMeters,
    required this.duration,
  });

  final List<GeoPoint> points;
  final double distanceMeters;
  final Duration duration;
}

class HomeTripEstimate {
  const HomeTripEstimate({required this.totalPrice, required this.duration});

  final double totalPrice;
  final Duration duration;
}

class HomeTripCancellationPolicy {
  const HomeTripCancellationPolicy({required this.freeCancellationWindow});

  final Duration freeCancellationWindow;
}

class HomeTripState {
  const HomeTripState({
    required this.uiState,
    required this.locale,
    required this.clientId,
    this.pickupQuery = '',
    this.destinationQuery = '',
    this.pickupSuggestions = const [],
    this.destinationSuggestions = const [],
    this.pickupPoint,
    this.destinationPoint,
    this.pickupLabel,
    this.destinationLabel,
    this.route,
    this.estimate,
    this.activeTrip,
    this.banner,
    this.cancellationPolicy,
    this.isRouting = false,
    this.isEstimating = false,
    this.isRequestingTrip = false,
    this.isCancellingTrip = false,
    this.isOnline = true,
  });

  final TripUiState uiState;
  final String locale;
  final String clientId;
  final String pickupQuery;
  final String destinationQuery;
  final List<PlaceSearchResult> pickupSuggestions;
  final List<PlaceSearchResult> destinationSuggestions;
  final GeoPoint? pickupPoint;
  final GeoPoint? destinationPoint;
  final String? pickupLabel;
  final String? destinationLabel;
  final HomeTripRoute? route;
  final HomeTripEstimate? estimate;
  final Trip? activeTrip;
  final HomeTripBanner? banner;
  final HomeTripCancellationPolicy? cancellationPolicy;
  final bool isRouting;
  final bool isEstimating;
  final bool isRequestingTrip;
  final bool isCancellingTrip;
  final bool isOnline;

  HomeTripState copyWith({
    TripUiState? uiState,
    String? locale,
    String? clientId,
    String? pickupQuery,
    String? destinationQuery,
    List<PlaceSearchResult>? pickupSuggestions,
    List<PlaceSearchResult>? destinationSuggestions,
    GeoPoint? pickupPoint,
    GeoPoint? destinationPoint,
    String? pickupLabel,
    String? destinationLabel,
    HomeTripRoute? route,
    HomeTripEstimate? estimate,
    Trip? activeTrip,
    HomeTripBanner? banner,
    bool clearBanner = false,
    HomeTripCancellationPolicy? cancellationPolicy,
    bool? isRouting,
    bool? isEstimating,
    bool? isRequestingTrip,
    bool? isCancellingTrip,
    bool? isOnline,
  }) {
    final resolvedBanner = clearBanner ? null : (banner ?? this.banner);
    return HomeTripState(
      uiState: uiState ?? this.uiState,
      locale: locale ?? this.locale,
      clientId: clientId ?? this.clientId,
      pickupQuery: pickupQuery ?? this.pickupQuery,
      destinationQuery: destinationQuery ?? this.destinationQuery,
      pickupSuggestions: pickupSuggestions ?? this.pickupSuggestions,
      destinationSuggestions:
          destinationSuggestions ?? this.destinationSuggestions,
      pickupPoint: pickupPoint ?? this.pickupPoint,
      destinationPoint: destinationPoint ?? this.destinationPoint,
      pickupLabel: pickupLabel ?? this.pickupLabel,
      destinationLabel: destinationLabel ?? this.destinationLabel,
      route: route ?? this.route,
      estimate: estimate ?? this.estimate,
      activeTrip: activeTrip ?? this.activeTrip,
      banner: resolvedBanner,
      cancellationPolicy: cancellationPolicy ?? this.cancellationPolicy,
      isRouting: isRouting ?? this.isRouting,
      isEstimating: isEstimating ?? this.isEstimating,
      isRequestingTrip: isRequestingTrip ?? this.isRequestingTrip,
      isCancellingTrip: isCancellingTrip ?? this.isCancellingTrip,
      isOnline: isOnline ?? this.isOnline,
    );
  }

  HomeTripState clearBanner() {
    return copyWith(clearBanner: true);
  }
}

class HomeTripController {
  HomeTripController({
    required LocationService locationService,
    required PlacesService placesService,
    required GeocodeService geocodeService,
    required RoutingService routingService,
    required EstimatesService estimatesService,
    required TripService tripService,
    required CancellationPolicyService cancellationPolicyService,
    required ConnectivityService connectivityService,
  }) : _locationService = locationService,
       _placesService = placesService,
       _geocodeService = geocodeService,
       _routingService = routingService,
       _estimatesService = estimatesService,
       _tripService = tripService,
       _cancellationPolicyService = cancellationPolicyService,
       _connectivityService = connectivityService,
       _state = const HomeTripState(
         uiState: NoActiveTrip(),
         locale: 'pt-PT',
         clientId: '',
       );

  final LocationService _locationService;
  final PlacesService _placesService;
  final GeocodeService _geocodeService;
  final RoutingService _routingService;
  final EstimatesService _estimatesService;
  final TripService _tripService;
  final CancellationPolicyService _cancellationPolicyService;
  final ConnectivityService _connectivityService;

  final StreamController<HomeTripState> _controller =
      StreamController<HomeTripState>.broadcast();
  HomeTripState _state;
  StreamSubscription<DeviceLocation>? _locationSubscription;
  StreamSubscription<Trip>? _tripSubscription;
  Timer? _pickupSearchDebounce;
  Timer? _destinationSearchDebounce;
  Timer? _routeDebounce;

  // Sequence tokens for Latest Wins concurrency pattern
  int _pickupSearchSequence = 0;
  int _destinationSearchSequence = 0;
  int _geocodeSequence = 0;
  int _routeSequence = 0;
  int _estimateSequence = 0;

  HomeTripState get state => _state;
  Stream<HomeTripState> get stream => _controller.stream;

  Future<void> handle(HomeTripEvent event) async {
    log(
      'HomeTripController: handling ${event.runtimeType}.',
      name: 'HomeTripController',
    );
    switch (event) {
      case HomeTripStarted(:final locale, :final clientId):
        _emit(
          _state.copyWith(
            locale: locale,
            clientId: clientId,
            isOnline: _connectivityService.isOnline,
          ),
        );
        _startLocationWatch();
        _startConnectivityWatch();
        await _loadCancellationPolicy();
        _transitionTo(const PickupSelectionState());
      case PickupQueryChanged(:final query):
        _emit(_state.copyWith(pickupQuery: query));
        _debouncePickupSearch(query);
      case DestinationQueryChanged(:final query):
        _emit(_state.copyWith(destinationQuery: query));
        _debounceDestinationSearch(query);
      case PickupSuggestionSelected(:final suggestion):
        _applyPickupSelection(suggestion);
      case DestinationSuggestionSelected(:final suggestion):
        _applyDestinationSelection(suggestion);
      case PickupPinUpdated(:final point):
        await _updatePickupPoint(point);
      case DestinationPinUpdated(:final point):
        await _updateDestinationPoint(point);
      case ConfirmPickupPressed():
        final current = _state.uiState;
        if (current is NoActiveTrip) {
          _transitionTo(const PickupSelectionState());
          return;
        }
        if (current is PickupSelectionState) {
          _transitionTo(
            DestinationSelectionState(
              selectedPickup: _state.pickupPoint,
              selectedDestination: _state.destinationPoint,
            ),
          );
        }
      case ConfirmDestinationPressed():
        final pickup = _state.pickupPoint;
        final destination = _state.destinationPoint;
        if (pickup != null && destination != null) {
          _transitionTo(
            TripPreviewState(
              selectedPickup: pickup,
              selectedDestination: destination,
            ),
          );
        }
      case RequestTripPressed():
        await _requestTrip();
      case CancelTripPressed():
        await _cancelTrip();
      case BannerDismissed(:final bannerId):
        if (_state.banner?.id == bannerId) {
          _emit(_state.clearBanner());
        }
    }
  }

  void dispose() {
    _pickupSearchDebounce?.cancel();
    _destinationSearchDebounce?.cancel();
    _routeDebounce?.cancel();
    _locationSubscription?.cancel();
    _tripSubscription?.cancel();
    _controller.close();
  }

  void _emit(HomeTripState next) {
    if (_state == next) {
      return;
    }
    _state = next;
    _controller.add(next);
  }

  void _transitionTo(TripUiState next) {
    final current = _state.uiState;
    if (current == next) {
      return;
    }
    if (!_canTransition(current, next)) {
      log(
        'HomeTripController: invalid transition ${current.name} → ${next.name}.',
        name: 'HomeTripController',
      );
      _emit(_state.copyWith(uiState: const RecoveryRequiredState()));
      return;
    }
    log(
      'HomeTripController: transition ${current.name} → ${next.name}.',
      name: 'HomeTripController',
    );
    _emit(_state.copyWith(uiState: next));
  }

  bool _canTransition(TripUiState from, TripUiState to) {
    if (from.runtimeType == to.runtimeType) {
      return true;
    }
    if (to is RecoveryRequiredState) {
      return true;
    }
    final allowed = _allowedTransitions[from.runtimeType];
    return allowed != null && allowed.contains(to.runtimeType);
  }

  void _startLocationWatch() {
    _locationSubscription?.cancel();
    _locationSubscription = _locationService.watchDeviceLocation().listen(
      (location) async {
        if (_state.pickupPoint != null) {
          return;
        }
        final point = GeoPoint(
          latitude: location.latitude,
          longitude: location.longitude,
        );
        await _updatePickupPoint(point, shouldUpdateQuery: false);
      },
      onError: (Object error, StackTrace stackTrace) {
        log(
          'HomeTripController: location stream failed.',
          name: 'HomeTripController',
          error: error,
          stackTrace: stackTrace,
        );
        _emitBanner(
          const HomeTripBanner(
            id: 'location-unavailable',
            kind: HomeTripBannerKind.location,
          ),
        );
      },
    );
  }

  void _startConnectivityWatch() {
    _connectivityService.onConnectivityChanged.listen(
      (isOnline) {
        log(
          'HomeTripController: connectivity changed isOnline=$isOnline.',
          name: 'HomeTripController',
        );
        _emit(_state.copyWith(isOnline: isOnline));

        if (isOnline) {
          // Online restored: trigger sync of estimates if location pair is set
          if (_state.pickupPoint != null && _state.destinationPoint != null) {
            log(
              'HomeTripController: reconnected, syncing estimates.',
              name: 'HomeTripController',
            );
            _scheduleRouteUpdate();
          }
        } else {
          // Offline: show offline banner
          _emitBanner(
            const HomeTripBanner(
              id: 'offline-mode',
              kind: HomeTripBannerKind.offline,
            ),
          );
        }
      },
      onError: (Object error, StackTrace stackTrace) {
        log(
          'HomeTripController: connectivity stream failed.',
          name: 'HomeTripController',
          error: error,
          stackTrace: stackTrace,
        );
      },
    );
  }

  Future<void> _loadCancellationPolicy() async {
    try {
      final policy = await _cancellationPolicyService.fetchPolicy();
      log(
        'HomeTripController: cancellation policy loaded.',
        name: 'HomeTripController',
      );
      _emit(_state.copyWith(cancellationPolicy: policy));
    } catch (error, stackTrace) {
      log(
        'HomeTripController: failed to load cancellation policy.',
        name: 'HomeTripController',
        error: error,
        stackTrace: stackTrace,
      );
      _emitBanner(
        const HomeTripBanner(
          id: 'cancellation-policy-failed',
          kind: HomeTripBannerKind.cancellationPolicy,
        ),
      );
    }
  }

  void _debouncePickupSearch(String query) {
    _pickupSearchDebounce?.cancel();
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      _emit(_state.copyWith(pickupSuggestions: const []));
      return;
    }
    final sequence = ++_pickupSearchSequence;
    _pickupSearchDebounce = Timer(const Duration(milliseconds: 350), () async {
      await _searchPlaces(query: trimmed, isPickup: true, sequence: sequence);
    });
  }

  void _debounceDestinationSearch(String query) {
    _destinationSearchDebounce?.cancel();
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      _emit(_state.copyWith(destinationSuggestions: const []));
      return;
    }
    final sequence = ++_destinationSearchSequence;
    _destinationSearchDebounce = Timer(
      const Duration(milliseconds: 350),
      () async {
        await _searchPlaces(
          query: trimmed,
          isPickup: false,
          sequence: sequence,
        );
      },
    );
  }

  Future<void> _searchPlaces({
    required String query,
    required bool isPickup,
    required int sequence,
  }) async {
    try {
      final results = await _placesService.searchPlaces(
        query: query,
        locale: _state.locale,
      );
      // Latest Wins: drop stale responses
      final currentSequence = isPickup
          ? _pickupSearchSequence
          : _destinationSearchSequence;
      if (sequence != currentSequence) {
        log(
          'HomeTripController: dropping stale search response '
          '${isPickup ? 'pickup' : 'destination'} sequence=$sequence current=$currentSequence.',
          name: 'HomeTripController',
        );
        return;
      }
      log(
        'HomeTripController: search ${isPickup ? 'pickup' : 'destination'} '
        'query="$query" results=${results.length}.',
        name: 'HomeTripController',
      );
      _emit(
        _state.copyWith(
          pickupSuggestions: isPickup ? results : _state.pickupSuggestions,
          destinationSuggestions: isPickup
              ? _state.destinationSuggestions
              : results,
        ),
      );
    } catch (error, stackTrace) {
      log(
        'HomeTripController: search failed, checking cache.',
        name: 'HomeTripController',
        error: error,
        stackTrace: stackTrace,
      );

      // Offline: try to return cached results
      final cachedResults = _placesService.getCachedResults(query);
      if (cachedResults != null && cachedResults.isNotEmpty) {
        log(
          'HomeTripController: returning ${cachedResults.length} cached results for "$query".',
          name: 'HomeTripController',
        );
        _emit(
          _state.copyWith(
            pickupSuggestions: isPickup
                ? cachedResults
                : _state.pickupSuggestions,
            destinationSuggestions: isPickup
                ? _state.destinationSuggestions
                : cachedResults,
          ),
        );
        // Show offline banner
        if (!_state.isOnline) {
          _emitBanner(
            const HomeTripBanner(
              id: 'search-offline-cached',
              kind: HomeTripBannerKind.offline,
            ),
          );
        }
        return;
      }

      // No cache, no connection: show offline message
      final bannerKind = !_state.isOnline
          ? HomeTripBannerKind.offline
          : HomeTripBannerKind.places;
      _emitBanner(
        HomeTripBanner(
          id: !_state.isOnline ? 'search-offline' : 'places-search-failed',
          kind: bannerKind,
        ),
      );
    }
  }

  void _applyPickupSelection(PlaceSearchResult suggestion) {
    _emit(
      _state.copyWith(
        pickupPoint: GeoPoint(
          latitude: suggestion.latitude,
          longitude: suggestion.longitude,
        ),
        pickupLabel: suggestion.label,
        pickupQuery: suggestion.label,
        pickupSuggestions: const [],
      ),
    );
    _scheduleRouteUpdate();
  }

  void _applyDestinationSelection(PlaceSearchResult suggestion) {
    _emit(
      _state.copyWith(
        destinationPoint: GeoPoint(
          latitude: suggestion.latitude,
          longitude: suggestion.longitude,
        ),
        destinationLabel: suggestion.label,
        destinationQuery: suggestion.label,
        destinationSuggestions: const [],
      ),
    );
    _scheduleRouteUpdate();
  }

  Future<void> _updatePickupPoint(
    GeoPoint point, {
    bool shouldUpdateQuery = true,
  }) async {
    _emit(_state.copyWith(pickupPoint: point));
    final sequence = ++_geocodeSequence;
    final label = await _reverseGeocode(point, sequence: sequence);
    if (label != null) {
      _emit(
        _state.copyWith(
          pickupLabel: label,
          pickupQuery: shouldUpdateQuery ? label : _state.pickupQuery,
        ),
      );
    }
    _scheduleRouteUpdate();
  }

  Future<void> _updateDestinationPoint(
    GeoPoint point, {
    bool shouldUpdateQuery = true,
  }) async {
    _emit(_state.copyWith(destinationPoint: point));
    final sequence = ++_geocodeSequence;
    final label = await _reverseGeocode(point, sequence: sequence);
    if (label != null) {
      _emit(
        _state.copyWith(
          destinationLabel: label,
          destinationQuery: shouldUpdateQuery ? label : _state.destinationQuery,
        ),
      );
    }
    _scheduleRouteUpdate();
  }

  Future<String?> _reverseGeocode(
    GeoPoint point, {
    required int sequence,
  }) async {
    try {
      final label = await _geocodeService.reverseGeocode(
        point: point,
        locale: _state.locale,
      );
      // Latest Wins: drop stale responses
      if (sequence != _geocodeSequence) {
        log(
          'HomeTripController: dropping stale geocode response sequence=$sequence current=$_geocodeSequence.',
          name: 'HomeTripController',
        );
        return null;
      }
      log(
        'HomeTripController: reverse geocode resolved=${label != null}.',
        name: 'HomeTripController',
      );
      return label;
    } catch (error, stackTrace) {
      log(
        'HomeTripController: reverse geocode failed.',
        name: 'HomeTripController',
        error: error,
        stackTrace: stackTrace,
      );
      _emitBanner(
        const HomeTripBanner(
          id: 'reverse-geocode-failed',
          kind: HomeTripBannerKind.geocode,
        ),
      );
      return null;
    }
  }

  void _scheduleRouteUpdate() {
    _routeDebounce?.cancel();
    if (_state.pickupPoint == null || _state.destinationPoint == null) {
      return;
    }
    _emit(_state.copyWith(isRouting: true, isEstimating: true));
    final routeSequence = ++_routeSequence;
    final estimateSequence = ++_estimateSequence;
    _routeDebounce = Timer(const Duration(milliseconds: 400), () async {
      await _updateRouteAndEstimate(
        routeSequence: routeSequence,
        estimateSequence: estimateSequence,
      );
    });
  }

  Future<void> _updateRouteAndEstimate({
    required int routeSequence,
    required int estimateSequence,
  }) async {
    final pickup = _state.pickupPoint;
    final destination = _state.destinationPoint;
    if (pickup == null || destination == null) {
      _emit(_state.copyWith(isRouting: false, isEstimating: false));
      return;
    }
    HomeTripRoute? route;
    try {
      route = await _routingService.buildRoute(
        pickup: pickup,
        destination: destination,
      );
      // Latest Wins: drop stale route responses
      if (routeSequence != _routeSequence) {
        log(
          'HomeTripController: dropping stale route response sequence=$routeSequence current=$_routeSequence.',
          name: 'HomeTripController',
        );
        _emit(_state.copyWith(isRouting: false));
        return;
      }
      log(
        'HomeTripController: route built distance=${route.distanceMeters}.',
        name: 'HomeTripController',
      );
      _emit(_state.copyWith(route: route, isRouting: false));
    } catch (error, stackTrace) {
      log(
        'HomeTripController: route update failed.',
        name: 'HomeTripController',
        error: error,
        stackTrace: stackTrace,
      );
      _emit(_state.copyWith(isRouting: false));
      _emitBanner(
        const HomeTripBanner(
          id: 'route-update-failed',
          kind: HomeTripBannerKind.routing,
        ),
      );
    }
    try {
      final estimate = await _estimatesService.estimate(
        pickup: pickup,
        destination: destination,
        route: route,
      );
      // Latest Wins: drop stale estimate responses
      if (estimateSequence != _estimateSequence) {
        log(
          'HomeTripController: dropping stale estimate response sequence=$estimateSequence current=$_estimateSequence.',
          name: 'HomeTripController',
        );
        _emit(_state.copyWith(isEstimating: false));
        return;
      }
      log(
        'HomeTripController: estimate updated price=${estimate.totalPrice}.',
        name: 'HomeTripController',
      );
      _emit(_state.copyWith(estimate: estimate, isEstimating: false));
    } catch (error, stackTrace) {
      log(
        'HomeTripController: estimate failed.',
        name: 'HomeTripController',
        error: error,
        stackTrace: stackTrace,
      );
      _emit(_state.copyWith(isEstimating: false));
      _emitBanner(
        const HomeTripBanner(
          id: 'estimate-failed',
          kind: HomeTripBannerKind.estimate,
        ),
      );
    }
  }

  Future<void> _requestTrip() async {
    final pickup = _state.pickupPoint;
    final destination = _state.destinationPoint;
    if (pickup == null || destination == null) {
      log(
        'HomeTripController: cannot request trip - missing locations.',
        name: 'HomeTripController',
      );
      return;
    }
    if (_state.isRequestingTrip) {
      return;
    }
    _emit(_state.copyWith(isRequestingTrip: true));
    _transitionTo(
      RequestSubmittingState(
        selectedPickup: pickup,
        selectedDestination: destination,
      ),
    );
    try {
      final trip = await _tripService.requestTrip(
        clientId: _state.clientId,
        pickup: pickup,
        destination: destination,
        route: _state.route,
        estimate: _state.estimate,
      );
      log(
        'HomeTripController: trip requested id=${trip.id}.',
        name: 'HomeTripController',
      );
      _emit(_state.copyWith(activeTrip: trip, isRequestingTrip: false));
      _transitionTo(const MatchingSearchingState());
      _watchTrip(trip.id);
    } catch (error, stackTrace) {
      log(
        'HomeTripController: trip request failed.',
        name: 'HomeTripController',
        error: error,
        stackTrace: stackTrace,
      );
      _emit(_state.copyWith(isRequestingTrip: false));
      _transitionTo(const MatchFailedState());
      _emitBanner(
        const HomeTripBanner(
          id: 'trip-request-failed',
          kind: HomeTripBannerKind.tripRequest,
        ),
      );
    }
  }

  void _watchTrip(String tripId) {
    _tripSubscription?.cancel();
    _tripSubscription = _tripService
        .watchTrip(tripId)
        .listen(
          (trip) {
            log(
              'HomeTripController: trip update status=${trip.status.name}.',
              name: 'HomeTripController',
            );
            _emit(_state.copyWith(activeTrip: trip));
            _transitionTo(_mapTripStatus(trip.status));
          },
          onError: (Object error, StackTrace stackTrace) {
            log(
              'HomeTripController: trip updates failed.',
              name: 'HomeTripController',
              error: error,
              stackTrace: stackTrace,
            );
            _emitBanner(
              const HomeTripBanner(
                id: 'trip-updates-failed',
                kind: HomeTripBannerKind.tripUpdates,
              ),
            );
          },
        );
  }

  Future<void> _cancelTrip() async {
    final tripId = _state.activeTrip?.id;
    if (tripId == null || _state.isCancellingTrip) {
      return;
    }
    _emit(_state.copyWith(isCancellingTrip: true));
    try {
      await _tripService.cancelTrip(tripId);
      log(
        'HomeTripController: trip cancelled id=$tripId.',
        name: 'HomeTripController',
      );
      _emit(_state.copyWith(isCancellingTrip: false));
      _transitionTo(const CanceledState());
    } catch (error, stackTrace) {
      log(
        'HomeTripController: trip cancellation failed.',
        name: 'HomeTripController',
        error: error,
        stackTrace: stackTrace,
      );
      _emit(_state.copyWith(isCancellingTrip: false));
      _emitBanner(
        const HomeTripBanner(
          id: 'trip-cancel-failed',
          kind: HomeTripBannerKind.tripCancellation,
        ),
      );
    }
  }

  void _emitBanner(HomeTripBanner banner) {
    _emit(_state.copyWith(banner: banner));
  }

  TripUiState _mapTripStatus(TripStatus status) {
    return switch (status) {
      TripStatus.requested => const MatchingSearchingState(),
      TripStatus.assigned => const AssignedPendingState(),
      TripStatus.accepted || TripStatus.enRoute => const DriverEnRouteState(),
      TripStatus.arrived => const ArrivedAtPickupState(),
      TripStatus.inTrip => const InTripState(),
      TripStatus.atDestination => const ArrivedDestinationState(),
      TripStatus.extensionWindow => const FinalizationWindowState(),
      TripStatus.finalized ||
      TripStatus.charged => const CompletedReceiptState(),
      TripStatus.declined => const MatchFailedState(),
      TripStatus.cancelledByClient => const CanceledState(),
      TripStatus.cancelledByDriver => const DriverCanceledState(),
      TripStatus.noShow => const RecoveryRequiredState(),
    };
  }

  static final Map<Type, Set<Type>> _allowedTransitions = {
    NoActiveTrip: {PickupSelectionState},
    PickupSelectionState: {DestinationSelectionState, NoActiveTrip},
    DestinationSelectionState: {TripPreviewState, PickupSelectionState},
    TripPreviewState: {
      RequestSubmittingState,
      DestinationSelectionState,
      NoActiveTrip,
    },
    RequestSubmittingState: {
      MatchingSearchingState,
      MatchFailedState,
      CanceledState,
    },
    MatchingSearchingState: {
      AssignedPendingState,
      MatchFailedState,
      CanceledState,
    },
    AssignedPendingState: {
      DriverEnRouteState,
      MatchFailedState,
      CanceledState,
      DriverCanceledState,
    },
    DriverEnRouteState: {
      ArrivedAtPickupState,
      CanceledState,
      DriverCanceledState,
    },
    ArrivedAtPickupState: {InTripState, CanceledState, DriverCanceledState},
    InTripState: {ArrivedDestinationState},
    ArrivedDestinationState: {FinalizationWindowState},
    FinalizationWindowState: {CompletedReceiptState},
    CompletedReceiptState: {NoActiveTrip},
    CanceledState: {NoActiveTrip},
    DriverCanceledState: {NoActiveTrip},
    MatchFailedState: {NoActiveTrip},
    RecoveryRequiredState: {NoActiveTrip, PickupSelectionState},
  };
}
