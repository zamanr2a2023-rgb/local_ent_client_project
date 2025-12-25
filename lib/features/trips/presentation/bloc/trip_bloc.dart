import 'dart:async';
import 'dart:developer';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../domain/entities/lat_lng.dart';
import '../../domain/entities/trip.dart';
import '../../domain/usecases/estimate_fare.dart';
import '../../domain/usecases/fetch_route_polyline.dart';
import '../../domain/usecases/request_trip.dart';
import '../../domain/usecases/update_trip_status.dart';
import '../../domain/usecases/watch_trip.dart';
import 'trip_event.dart';
import 'trip_failure_reason.dart';
import 'trip_state.dart';

class TripBloc extends Bloc<TripEvent, TripState> {
  TripBloc({
    required EstimateFareUseCase estimateFareUseCase,
    required RequestTripUseCase requestTripUseCase,
    required WatchTripUseCase watchTripUseCase,
    required UpdateTripStatusUseCase updateTripStatusUseCase,
    required FetchRoutePolylineUseCase fetchRoutePolylineUseCase,
  })  : _estimateFareUseCase = estimateFareUseCase,
        _requestTripUseCase = requestTripUseCase,
        _watchTripUseCase = watchTripUseCase,
        _updateTripStatusUseCase = updateTripStatusUseCase,
        _fetchRoutePolylineUseCase = fetchRoutePolylineUseCase,
        super(TripState.initial()) {
    on<TripEstimateRequested>(_onTripEstimateRequested);
    on<TripRequested>(_onTripRequested);
    on<TripWatchStarted>(_onTripWatchStarted);
    on<TripStatusUpdated>(_onTripStatusUpdated);
    on<TripCancelled>(_onTripCancelled);
    on<TripWatchUpdated>(_onTripWatchUpdated);
    on<TripWatchFailed>(_onTripWatchFailed);
    on<TripCompletionHandled>(_onTripCompletionHandled);
  }

  final EstimateFareUseCase _estimateFareUseCase;
  final RequestTripUseCase _requestTripUseCase;
  final WatchTripUseCase _watchTripUseCase;
  final UpdateTripStatusUseCase _updateTripStatusUseCase;
  final FetchRoutePolylineUseCase _fetchRoutePolylineUseCase;
  StreamSubscription<Trip>? _tripSubscription;

  Future<void> _onTripEstimateRequested(
    TripEstimateRequested event,
    Emitter<TripState> emit,
  ) async {
    log(
      'TripBloc: requesting estimate for driverId=${event.driverId}.',
      name: 'TripBloc',
    );
    emit(state.copyWith(status: TripStateStatus.loading, failureReason: null));

    try {
      final fareEstimate = await _estimateFareUseCase.execute(
        pickup: event.pickup,
        destination: event.destination,
        driverId: event.driverId,
      );
      final polylineEntities = await _fetchRoutePolylineUseCase.execute(
        pickup: event.pickup,
        destination: event.destination,
      );
      final polyline = _toUiPolyline(polylineEntities);
      emit(
        state.copyWith(
          status: TripStateStatus.success,
          fareEstimate: fareEstimate,
          polyline: polyline,
          failureReason: null,
        ),
      );
    } catch (error, stackTrace) {
      log(
        'TripBloc: fare estimation failed.',
        name: 'TripBloc',
        error: error,
        stackTrace: stackTrace,
      );
      emit(
        state.copyWith(
          status: TripStateStatus.failure,
          failureReason: TripFailureReason.estimateFailed,
        ),
      );
    }
  }

  Future<void> _onTripRequested(
    TripRequested event,
    Emitter<TripState> emit,
  ) async {
    log(
      'TripBloc: requesting trip for clientId=${event.clientId}, '
      'driverId=${event.driverId}.',
      name: 'TripBloc',
    );
    emit(state.copyWith(status: TripStateStatus.loading, failureReason: null));

    try {
      final fareEstimate = state.fareEstimate ??
          await _estimateFareUseCase.execute(
            pickup: event.pickup,
            destination: event.destination,
            driverId: event.driverId,
          );
      final polyline = state.polyline ??
          _toUiPolyline(
            await _fetchRoutePolylineUseCase.execute(
              pickup: event.pickup,
              destination: event.destination,
            ),
          );
      final trip = await _requestTripUseCase.execute(
        clientId: event.clientId,
        driverId: event.driverId,
        pickup: event.pickup,
        destination: event.destination,
        fareEstimate: fareEstimate,
      );
      emit(
        state.copyWith(
          status: TripStateStatus.success,
          fareEstimate: fareEstimate,
          activeTrip: trip,
          polyline: polyline,
          failureReason: null,
        ),
      );
      add(TripWatchStarted(trip.id));
    } catch (error, stackTrace) {
      log(
        'TripBloc: trip request failed.',
        name: 'TripBloc',
        error: error,
        stackTrace: stackTrace,
      );
      emit(
        state.copyWith(
          status: TripStateStatus.failure,
          failureReason: TripFailureReason.requestFailed,
        ),
      );
    }
  }

  Future<void> _onTripWatchStarted(
    TripWatchStarted event,
    Emitter<TripState> emit,
  ) async {
    log('TripBloc: watching tripId=${event.tripId}.', name: 'TripBloc');
    emit(state.copyWith(status: TripStateStatus.loading, failureReason: null));
    await _tripSubscription?.cancel();
    _tripSubscription = _watchTripUseCase.execute(event.tripId).listen(
      (trip) => add(TripWatchUpdated(trip)),
      onError: (error, stackTrace) {
        log(
          'TripBloc: trip watch failed for ${event.tripId}.',
          name: 'TripBloc',
          error: error,
          stackTrace: stackTrace,
        );
        add(const TripWatchFailed(TripFailureReason.watchFailed));
      },
    );
  }

  Future<void> _onTripStatusUpdated(
    TripStatusUpdated event,
    Emitter<TripState> emit,
  ) async {
    log(
      'TripBloc: updating tripId=${event.tripId} to status=${event.status.name}.',
      name: 'TripBloc',
    );
    emit(state.copyWith(status: TripStateStatus.loading, failureReason: null));
    try {
      await _updateTripStatusUseCase.execute(event.tripId, event.status);
      final updatedTrip = _updateActiveTripStatus(event);
      emit(
        state.copyWith(
          status: TripStateStatus.success,
          activeTrip: updatedTrip,
          completedTrip: _completedTripForStatus(updatedTrip),
          failureReason: null,
        ),
      );
    } catch (error, stackTrace) {
      log(
        'TripBloc: failed to update trip status.',
        name: 'TripBloc',
        error: error,
        stackTrace: stackTrace,
      );
      emit(
        state.copyWith(
          status: TripStateStatus.failure,
          failureReason: TripFailureReason.updateFailed,
        ),
      );
    }
  }

  void _onTripCancelled(TripCancelled event, Emitter<TripState> emit) {
    log('TripBloc: cancelling tripId=${event.tripId}.', name: 'TripBloc');
    add(TripStatusUpdated(tripId: event.tripId, status: TripStatus.cancelled));
  }

  void _onTripWatchUpdated(
    TripWatchUpdated event,
    Emitter<TripState> emit,
  ) {
    log('TripBloc: trip update received for ${event.trip.id}.', name: 'TripBloc');
    if (event.trip.status == TripStatus.completed &&
        state.completedTrip?.id != event.trip.id) {
      log(
        'TripBloc: trip completed for ${event.trip.id}.',
        name: 'TripBloc',
      );
    }
    emit(
      state.copyWith(
        status: TripStateStatus.success,
        activeTrip: event.trip,
        completedTrip: _completedTripForStatus(event.trip),
        failureReason: null,
      ),
    );
  }

  void _onTripWatchFailed(
    TripWatchFailed event,
    Emitter<TripState> emit,
  ) {
    emit(
      state.copyWith(
        status: TripStateStatus.failure,
        failureReason: event.reason,
      ),
    );
  }

  void _onTripCompletionHandled(
    TripCompletionHandled event,
    Emitter<TripState> emit,
  ) {
    emit(state.copyWith(clearCompletedTrip: true));
  }

  Trip? _updateActiveTripStatus(TripStatusUpdated event) {
    final currentTrip = state.activeTrip;
    if (currentTrip == null || currentTrip.id != event.tripId) {
      return currentTrip;
    }
    return Trip(
      id: currentTrip.id,
      clientId: currentTrip.clientId,
      driverId: currentTrip.driverId,
      pickup: currentTrip.pickup,
      destination: currentTrip.destination,
      status: event.status,
      estimatedPrice: currentTrip.estimatedPrice,
      distanceKm: currentTrip.distanceKm,
      durationMinutes: currentTrip.durationMinutes,
      createdAt: currentTrip.createdAt,
    );
  }

  Trip? _completedTripForStatus(Trip? trip) {
    if (trip == null) {
      return null;
    }
    if (trip.status != TripStatus.completed) {
      return state.completedTrip;
    }
    return trip;
  }

  List<LatLng> _toUiPolyline(List<LatLngEntity> points) {
    return points
        .map(
          (point) => LatLng(point.latitude, point.longitude),
        )
        .toList();
  }

  @override
  Future<void> close() async {
    log('TripBloc: closing subscriptions.', name: 'TripBloc');
    await _tripSubscription?.cancel();
    return super.close();
  }
}
