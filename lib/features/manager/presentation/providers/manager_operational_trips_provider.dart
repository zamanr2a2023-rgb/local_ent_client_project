import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../trips/domain/entities/trip.dart';
import '../../../trips/application/providers/trips_domain_providers.dart';
import '../../../trips/domain/usecases/get_operational_trips_page.dart';

class ManagerOperationalTripsState {
  const ManagerOperationalTripsState({
    required this.isLoading,
    required this.isLoadingMore,
    required this.hasMore,
    required this.trips,
    required this.errorMessage,
  });

  final bool isLoading;
  final bool isLoadingMore;
  final bool hasMore;
  final List<Trip> trips;
  final String? errorMessage;

  ManagerOperationalTripsState copyWith({
    bool? isLoading,
    bool? isLoadingMore,
    bool? hasMore,
    List<Trip>? trips,
    String? errorMessage,
  }) {
    return ManagerOperationalTripsState(
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasMore: hasMore ?? this.hasMore,
      trips: trips ?? this.trips,
      errorMessage: errorMessage,
    );
  }
}

class ManagerOperationalTripsController
    extends StateNotifier<ManagerOperationalTripsState> {
  ManagerOperationalTripsController(this._getOperationalTripsPage)
    : super(
        const ManagerOperationalTripsState(
          isLoading: false,
          isLoadingMore: false,
          hasMore: false,
          trips: <Trip>[],
          errorMessage: null,
        ),
      );

  final GetOperationalTripsPage _getOperationalTripsPage;
  static const int _pageSize = 20;
  String? _nextCursorTripId;
  final List<Trip> _loadedTrips = <Trip>[];

  Future<void> load() async {
    state = state.copyWith(
      isLoading: true,
      isLoadingMore: false,
      hasMore: false,
      trips: const <Trip>[],
      errorMessage: null,
    );
    _loadedTrips.clear();
    _nextCursorTripId = null;
    developer.log(
      'A carregar lista operacional para manager.',
      name: 'ManagerOperationalTripsProvider',
    );
    try {
      final page = await _getOperationalTripsPage(
        pageSize: _pageSize,
      );
      _loadedTrips.addAll(page.trips);
      _nextCursorTripId = page.nextCursorTripId;
      state = state.copyWith(
        isLoading: false,
        hasMore: page.hasMore,
        trips: _loadedTrips,
      );
    } catch (error, stackTrace) {
      developer.log(
        'Falha ao carregar viagens operacionais.',
        name: 'ManagerOperationalTripsProvider',
        error: error,
        stackTrace: stackTrace,
      );
      state = state.copyWith(
        isLoading: false,
        hasMore: false,
        errorMessage: 'Não foi possível carregar as viagens operacionais.',
      );
    }
  }

  Future<void> loadMore() async {
    if (state.isLoading || state.isLoadingMore || !state.hasMore) {
      return;
    }
    final cursorTripId = _nextCursorTripId;
    if (cursorTripId == null || cursorTripId.isEmpty) {
      state = state.copyWith(hasMore: false);
      return;
    }
    state = state.copyWith(isLoadingMore: true, errorMessage: null);
    try {
      final page = await _getOperationalTripsPage(
        cursorTripId: cursorTripId,
        pageSize: _pageSize,
      );
      _loadedTrips.addAll(page.trips);
      _nextCursorTripId = page.nextCursorTripId;
      state = state.copyWith(
        isLoadingMore: false,
        hasMore: page.hasMore,
        trips: _loadedTrips,
      );
    } catch (error, stackTrace) {
      developer.log(
        'Falha ao carregar mais viagens operacionais.',
        name: 'ManagerOperationalTripsProvider',
        error: error,
        stackTrace: stackTrace,
      );
      state = state.copyWith(
        isLoadingMore: false,
      );
    }
  }
}

final managerOperationalTripsProvider =
    StateNotifierProvider.autoDispose<
      ManagerOperationalTripsController,
      ManagerOperationalTripsState
    >((ref) {
      return ManagerOperationalTripsController(
        ref.watch(getOperationalTripsPageProvider),
      )..load();
    });

final managerTripByIdProvider = StreamProvider.autoDispose
    .family<Trip?, String>((ref, tripId) {
      developer.log(
        'A observar viagem operacional $tripId.',
        name: 'ManagerOperationalTripsProvider',
      );
      return ref.watch(watchTripByIdProvider)(tripId);
    });
