import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/domain/entities/sort_order.dart';
import '../../../trips/application/providers/trips_domain_providers.dart';
import '../../../trips/domain/entities/operational_trip_filter.dart';
import '../../../trips/domain/entities/trip.dart';
import '../../../trips/domain/entities/trip_date_range.dart';
import '../../../trips/domain/usecases/get_operational_trips_page.dart';

enum ManagerOperationalTripsFailure {
  loadFailed,
}

class ManagerOperationalTripsState {
  const ManagerOperationalTripsState({
    required this.isLoading,
    required this.isLoadingMore,
    required this.hasMore,
    required this.trips,
    required this.dateRange,
    required this.status,
    required this.sortOrder,
    required this.searchQuery,
    required this.failure,
  });

  final bool isLoading;
  final bool isLoadingMore;
  final bool hasMore;
  final List<Trip> trips;
  final TripDateRange? dateRange;
  final OperationalTripStatusFilter status;
  final SortOrder sortOrder;
  final String searchQuery;
  final ManagerOperationalTripsFailure? failure;

  bool get hasActiveFilters {
    return dateRange != null ||
        status != OperationalTripStatusFilter.all ||
        sortOrder == SortOrder.ascending ||
        searchQuery.trim().isNotEmpty;
  }

  ManagerOperationalTripsState copyWith({
    bool? isLoading,
    bool? isLoadingMore,
    bool? hasMore,
    List<Trip>? trips,
    TripDateRange? dateRange,
    OperationalTripStatusFilter? status,
    SortOrder? sortOrder,
    String? searchQuery,
    ManagerOperationalTripsFailure? failure,
    bool clearDateRange = false,
  }) {
    return ManagerOperationalTripsState(
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasMore: hasMore ?? this.hasMore,
      trips: trips ?? this.trips,
      dateRange: clearDateRange ? null : dateRange ?? this.dateRange,
      status: status ?? this.status,
      sortOrder: sortOrder ?? this.sortOrder,
      searchQuery: searchQuery ?? this.searchQuery,
      failure: failure,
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
          dateRange: null,
          status: OperationalTripStatusFilter.all,
          sortOrder: SortOrder.descending,
          searchQuery: '',
          failure: null,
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
      failure: null,
    );
    _loadedTrips.clear();
    _nextCursorTripId = null;
    developer.log(
      'A carregar lista operacional para manager.',
      name: 'ManagerOperationalTripsProvider',
      error: {
        'status': state.status.name,
        'sortOrder': state.sortOrder.name,
      },
    );
    try {
      final page = await _getOperationalTripsPage(
        filter: OperationalTripFilter(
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
        'Falha ao carregar viagens operacionais.',
        name: 'ManagerOperationalTripsProvider',
        error: error,
        stackTrace: stackTrace,
      );
      state = state.copyWith(
        isLoading: false,
        hasMore: false,
        failure: ManagerOperationalTripsFailure.loadFailed,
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
    state = state.copyWith(isLoadingMore: true, failure: null);
    try {
      final page = await _getOperationalTripsPage(
        filter: OperationalTripFilter(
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

  Future<void> updateDateRange(TripDateRange? range) async {
    state = state.copyWith(dateRange: range, failure: null);
    await load();
  }

  Future<void> clearDateRange() async {
    state = state.copyWith(clearDateRange: true, failure: null);
    await load();
  }

  Future<void> updateStatus(OperationalTripStatusFilter status) async {
    state = state.copyWith(status: status, failure: null);
    await load();
  }

  Future<void> updateSortOrder(SortOrder sortOrder) async {
    if (sortOrder == state.sortOrder) {
      return;
    }
    state = state.copyWith(sortOrder: sortOrder, failure: null);
    await load();
  }

  void updateSearchQuery(String query) {
    state = state.copyWith(searchQuery: query, failure: null);
    _applyClientSideSearch();
  }

  Future<void> resetFilters() async {
    state = state.copyWith(
      clearDateRange: true,
      status: OperationalTripStatusFilter.all,
      sortOrder: SortOrder.descending,
      searchQuery: '',
      failure: null,
    );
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
      failure: null,
    );
  }

  bool _tripMatchesQuery(Trip trip, String query) {
    final candidates = <String>[
      trip.id,
      trip.pickup.address,
      trip.destination.address,
      trip.participants.clientSummary?.displayName ?? '',
      trip.participants.driverSummary?.displayName ?? '',
    ];
    return candidates.any((value) => _normalize(value).contains(query));
  }

  String _normalize(String? value) {
    if (value == null) {
      return '';
    }
    return value.trim().toLowerCase();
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
