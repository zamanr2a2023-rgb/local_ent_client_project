import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/domain/entities/sort_order.dart';
import '../../../../core/services/preferences/list_filters_preferences_service.dart';
import '../../../../core/services/providers/list_filters_preferences_service_provider.dart';
import '../../../auth/application/providers/auth_domain_providers.dart';
import '../../../auth/domain/usecases/get_current_user_id.dart';
import '../../../trips/application/providers/trips_domain_providers.dart';
import '../../../trips/domain/entities/driver_trip_filter.dart';
import '../../../trips/domain/entities/trip.dart';
import '../../../trips/domain/entities/trip_date_range.dart';
import '../../../trips/domain/usecases/get_driver_trips_page.dart';

class DriverTripsOverviewState {
  const DriverTripsOverviewState({
    required this.isLoading,
    required this.isLoadingMore,
    required this.hasMore,
    required this.trips,
    required this.dateRange,
    required this.status,
    required this.sortOrder,
    required this.searchQuery,
    required this.errorMessage,
  });

  final bool isLoading;
  final bool isLoadingMore;
  final bool hasMore;
  final List<Trip> trips;
  final TripDateRange dateRange;
  final DriverTripStatusFilter status;
  final SortOrder sortOrder;
  final String searchQuery;
  final String? errorMessage;

  bool get hasActiveFilters {
    return !_isTodayRange(dateRange) ||
        status != DriverTripStatusFilter.all ||
        sortOrder == SortOrder.ascending ||
        searchQuery.trim().isNotEmpty;
  }

  DriverTripsOverviewState copyWith({
    bool? isLoading,
    bool? isLoadingMore,
    bool? hasMore,
    List<Trip>? trips,
    TripDateRange? dateRange,
    DriverTripStatusFilter? status,
    SortOrder? sortOrder,
    String? searchQuery,
    String? errorMessage,
  }) {
    return DriverTripsOverviewState(
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasMore: hasMore ?? this.hasMore,
      trips: trips ?? this.trips,
      dateRange: dateRange ?? this.dateRange,
      status: status ?? this.status,
      sortOrder: sortOrder ?? this.sortOrder,
      searchQuery: searchQuery ?? this.searchQuery,
      errorMessage: errorMessage,
    );
  }

  static bool _isTodayRange(TripDateRange range) {
    final now = DateTime.now();
    final today = TripDateRange(
      start: DateTime(now.year, now.month, now.day),
      end: DateTime(now.year, now.month, now.day, 23, 59, 59, 999),
    );
    final start = range.start;
    final end = range.end;
    if (start == null || end == null) {
      return false;
    }
    return start == today.start && end == today.end;
  }
}

class DriverTripsOverviewController
    extends StateNotifier<DriverTripsOverviewState> {
  DriverTripsOverviewController(
    this._getDriverTripsPage,
    this._getCurrentUserId,
    this._preferencesService,
  ) : super(
        DriverTripsOverviewState(
          isLoading: false,
          isLoadingMore: false,
          hasMore: false,
          trips: const [],
          dateRange: _todayRange(),
          status: DriverTripStatusFilter.all,
          sortOrder: SortOrder.descending,
          searchQuery: '',
          errorMessage: null,
        ),
      );

  final GetDriverTripsPage _getDriverTripsPage;
  final GetCurrentUserId _getCurrentUserId;
  final ListFiltersPreferencesService _preferencesService;

  static const int _pageSize = 20;
  static const String _prefsScope = 'driverTrips';

  String? _nextCursorTripId;
  final List<Trip> _loadedTrips = <Trip>[];

  Future<void> initialize() async {
    await _restoreFilters();
    await load();
  }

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
      'A carregar viagens do motorista com filtros.',
      name: 'DriverTripsOverviewController',
    );
    try {
      final page = await _getDriverTripsPage(
        driverId: driverId,
        filter: DriverTripFilter(
          dateRange: state.dateRange,
          status: state.status,
          sortOrder: state.sortOrder,
        ),
        pageSize: _pageSize,
      );
      _loadedTrips.addAll(page.trips);
      _nextCursorTripId = page.nextCursorTripId;
      _applyClientSideSearch(hasMore: page.hasMore);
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
        filter: DriverTripFilter(
          dateRange: state.dateRange,
          status: state.status,
          sortOrder: state.sortOrder,
        ),
        cursorTripId: cursorTripId,
        pageSize: _pageSize,
      );
      _loadedTrips.addAll(page.trips);
      _nextCursorTripId = page.nextCursorTripId;
      _applyClientSideSearch(hasMore: page.hasMore, isLoadingMore: false);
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
    state = state.copyWith(dateRange: range, errorMessage: null);
    await _persistFilters();
    await load();
  }

  Future<void> resetToToday() async {
    state = state.copyWith(dateRange: _todayRange(), errorMessage: null);
    await _persistFilters();
    await load();
  }

  Future<void> updateStatus(DriverTripStatusFilter status) async {
    state = state.copyWith(status: status, errorMessage: null);
    await _persistFilters();
    await load();
  }

  Future<void> updateSortOrder(SortOrder sortOrder) async {
    if (sortOrder == state.sortOrder) {
      return;
    }
    state = state.copyWith(sortOrder: sortOrder, errorMessage: null);
    await _persistFilters();
    await load();
  }

  Future<void> updateSearchQuery(String query) async {
    state = state.copyWith(searchQuery: query, errorMessage: null);
    _applyClientSideSearch();
    await _persistFilters();
  }

  Future<void> resetFilters() async {
    state = state.copyWith(
      dateRange: _todayRange(),
      status: DriverTripStatusFilter.all,
      sortOrder: SortOrder.descending,
      searchQuery: '',
      errorMessage: null,
    );
    await _preferencesService.clear(_prefsScope);
    await load();
  }

  void _applyClientSideSearch({bool? hasMore, bool? isLoadingMore}) {
    final query = _normalize(state.searchQuery);
    final filtered = query.isEmpty
        ? _loadedTrips
        : _loadedTrips.where((trip) => _tripMatchesQuery(trip, query)).toList();
    state = state.copyWith(
      isLoading: false,
      isLoadingMore: isLoadingMore ?? false,
      hasMore: hasMore ?? state.hasMore,
      trips: filtered,
      errorMessage: null,
    );
    developer.log(
      'Viagens do motorista filtradas localmente.',
      name: 'DriverTripsOverviewController',
      error: {'queryLength': query.length, 'resultCount': filtered.length},
    );
  }

  bool _tripMatchesQuery(Trip trip, String query) {
    final candidates = <String>[
      trip.id,
      trip.pickup.address,
      trip.destination.address,
      trip.participants.clientSummary?.displayName ?? '',
    ];
    return candidates.any((value) => _normalize(value).contains(query));
  }

  Future<void> _restoreFilters() async {
    final persisted = await _preferencesService.read(_prefsScope);
    if (persisted == null) {
      return;
    }

    final sortOrderName = persisted['sortOrder'] as String?;
    final statusName = persisted['status'] as String?;
    final searchQuery = persisted['searchQuery'] as String? ?? '';
    final startMs = persisted['dateStartMs'] as int?;
    final endMs = persisted['dateEndMs'] as int?;

    final sortOrder = SortOrder.values.cast<SortOrder?>().firstWhere(
      (value) => value?.name == sortOrderName,
      orElse: () => SortOrder.descending,
    );
    final status = DriverTripStatusFilter.values
        .cast<DriverTripStatusFilter?>()
        .firstWhere(
          (value) => value?.name == statusName,
          orElse: () => DriverTripStatusFilter.all,
        );

    final dateRange = (startMs != null && endMs != null)
        ? TripDateRange(
            start: DateTime.fromMillisecondsSinceEpoch(startMs),
            end: DateTime.fromMillisecondsSinceEpoch(endMs),
          )
        : _todayRange();

    state = state.copyWith(
      dateRange: dateRange,
      status: status,
      sortOrder: sortOrder,
      searchQuery: searchQuery,
      errorMessage: null,
    );
  }

  Future<void> _persistFilters() {
    return _preferencesService.write(_prefsScope, <String, dynamic>{
      'dateStartMs': state.dateRange.start?.millisecondsSinceEpoch,
      'dateEndMs': state.dateRange.end?.millisecondsSinceEpoch,
      'status': state.status.name,
      'sortOrder': state.sortOrder.name,
      'searchQuery': state.searchQuery,
    });
  }

  String _normalize(String? value) {
    if (value == null) {
      return '';
    }
    return value.trim().toLowerCase();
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
        ref.watch(listFiltersPreferencesServiceProvider),
      )..initialize();
    });
