import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/application/providers/auth_domain_providers.dart';
import '../../../auth/domain/usecases/get_current_user_id.dart';
import '../../../trips/domain/entities/trip.dart';
import '../../../trips/domain/entities/trip_date_range.dart';
import '../../../trips/application/providers/trips_domain_providers.dart';
import '../../../trips/domain/usecases/get_driver_trips_page.dart';

class DriverTripsOverviewState {
  const DriverTripsOverviewState({
    required this.isLoading,
    required this.isLoadingMore,
    required this.hasMore,
    required this.trips,
    required this.dateRange,
    required this.errorMessage,
  });

  final bool isLoading;
  final bool isLoadingMore;
  final bool hasMore;
  final List<Trip> trips;
  final TripDateRange dateRange;
  final String? errorMessage;

  DriverTripsOverviewState copyWith({
    bool? isLoading,
    bool? isLoadingMore,
    bool? hasMore,
    List<Trip>? trips,
    TripDateRange? dateRange,
    String? errorMessage,
  }) {
    return DriverTripsOverviewState(
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasMore: hasMore ?? this.hasMore,
      trips: trips ?? this.trips,
      dateRange: dateRange ?? this.dateRange,
      errorMessage: errorMessage,
    );
  }
}

class DriverTripsOverviewController
    extends StateNotifier<DriverTripsOverviewState> {
  DriverTripsOverviewController(
    this._getDriverTripsPage,
    this._getCurrentUserId,
  ) : super(
        DriverTripsOverviewState(
          isLoading: false,
          isLoadingMore: false,
          hasMore: false,
          trips: const [],
          dateRange: _todayRange(),
          errorMessage: null,
        ),
      );

  final GetDriverTripsPage _getDriverTripsPage;
  final GetCurrentUserId _getCurrentUserId;
  static const int _pageSize = 20;
  String? _nextCursorTripId;
  final List<Trip> _loadedTrips = <Trip>[];

  Future<void> load() async {
    final driverId = _getCurrentUserId();
    if (driverId == null || driverId.isEmpty) {
      developer.log(
        'Motorista autenticado indisponível para viagens.',
        name: 'DriverTripsOverviewController',
      );
      state = state.copyWith(
        errorMessage: 'Não foi possível obter o motorista autenticado.',
      );
      return;
    }
    state = state.copyWith(
      isLoading: true,
      isLoadingMore: false,
      hasMore: false,
      errorMessage: null,
      trips: const <Trip>[],
    );
    _loadedTrips.clear();
    _nextCursorTripId = null;
    developer.log(
      'A carregar viagens do motorista.',
      name: 'DriverTripsOverviewController',
    );
    try {
      final page = await _getDriverTripsPage(
        driverId: driverId,
        dateRange: state.dateRange,
        pageSize: _pageSize,
      );
      _loadedTrips.addAll(page.trips);
      _nextCursorTripId = page.nextCursorTripId;
      developer.log(
        'Viagens carregadas: ${_loadedTrips.length}.',
        name: 'DriverTripsOverviewController',
      );
      state = state.copyWith(
        isLoading: false,
        isLoadingMore: false,
        hasMore: page.hasMore,
        trips: _loadedTrips,
      );
    } catch (error, stackTrace) {
      developer.log(
        'Erro ao carregar viagens do motorista: $error',
        name: 'DriverTripsOverviewController',
        stackTrace: stackTrace,
      );
      state = state.copyWith(
        isLoading: false,
        isLoadingMore: false,
        hasMore: false,
        errorMessage: 'Não foi possível carregar as viagens.',
      );
    }
  }

  Future<void> loadMore() async {
    final driverId = _getCurrentUserId();
    if (driverId == null || driverId.isEmpty) {
      return;
    }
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
      final page = await _getDriverTripsPage(
        driverId: driverId,
        dateRange: state.dateRange,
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
        'Erro ao carregar mais viagens do motorista: $error',
        name: 'DriverTripsOverviewController',
        stackTrace: stackTrace,
      );
      state = state.copyWith(
        isLoadingMore: false,
      );
    }
  }

  Future<void> updateDateRange(TripDateRange range) async {
    developer.log(
      'A atualizar intervalo de datas para ${range.start} - ${range.end}.',
      name: 'DriverTripsOverviewController',
    );
    state = state.copyWith(dateRange: range, errorMessage: null);
    await load();
  }

  Future<void> resetToToday() async {
    developer.log(
      'A definir intervalo para hoje.',
      name: 'DriverTripsOverviewController',
    );
    state = state.copyWith(dateRange: _todayRange(), errorMessage: null);
    await load();
  }

  static TripDateRange _todayRange() {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day);
    final end = DateTime(now.year, now.month, now.day, 23, 59, 59, 999);
    return TripDateRange(start: start, end: end);
  }
}

final driverTripsOverviewProvider =
    StateNotifierProvider.autoDispose<
      DriverTripsOverviewController,
      DriverTripsOverviewState
    >((ref) {
      return DriverTripsOverviewController(
        ref.watch(getDriverTripsPageProvider),
        ref.watch(getCurrentUserIdProvider),
      )..load();
    });
