import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/domain/entities/sort_order.dart';
import '../../../../core/services/preferences/list_filters_preferences_service.dart';
import '../../../../core/services/providers/list_filters_preferences_service_provider.dart';
import '../../../auth/application/providers/auth_domain_providers.dart';
import '../../../auth/domain/usecases/get_current_user_id.dart';
import '../../../trips/application/providers/trips_domain_providers.dart';
import '../../../trips/domain/entities/client_trip_filter.dart';
import '../../../trips/domain/entities/client_trip_overview.dart';
import '../../../trips/domain/entities/client_trip_status.dart';
import '../../../trips/domain/entities/trip.dart';
import '../../../trips/domain/entities/trip_date_range.dart';
import '../../../trips/domain/usecases/build_client_trip_overview.dart';
import '../../../trips/domain/usecases/get_client_trips_page.dart';

class ClientTripsOverviewState {
  const ClientTripsOverviewState({
    required this.isLoading,
    required this.isLoadingMore,
    required this.hasMore,
    required this.sections,
    required this.statusFilter,
    required this.dateRange,
    required this.sortOrder,
    required this.searchQuery,
    required this.errorMessage,
  });

  final bool isLoading;
  final bool isLoadingMore;
  final bool hasMore;
  final List<ClientTripSection> sections;
  final ClientTripStatus? statusFilter;
  final TripDateRange? dateRange;
  final SortOrder sortOrder;
  final String searchQuery;
  final String? errorMessage;

  bool get hasActiveFilters {
    return statusFilter != null ||
        dateRange != null ||
        searchQuery.trim().isNotEmpty ||
        sortOrder == SortOrder.ascending;
  }

  ClientTripsOverviewState copyWith({
    bool? isLoading,
    bool? isLoadingMore,
    bool? hasMore,
    List<ClientTripSection>? sections,
    ClientTripStatus? statusFilter,
    TripDateRange? dateRange,
    SortOrder? sortOrder,
    String? searchQuery,
    String? errorMessage,
    bool clearStatusFilter = false,
    bool clearDateRange = false,
  }) {
    return ClientTripsOverviewState(
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasMore: hasMore ?? this.hasMore,
      sections: sections ?? this.sections,
      statusFilter: clearStatusFilter
          ? null
          : statusFilter ?? this.statusFilter,
      dateRange: clearDateRange ? null : dateRange ?? this.dateRange,
      sortOrder: sortOrder ?? this.sortOrder,
      searchQuery: searchQuery ?? this.searchQuery,
      errorMessage: errorMessage,
    );
  }
}

class ClientTripsOverviewController
    extends StateNotifier<ClientTripsOverviewState> {
  ClientTripsOverviewController(
    this._getClientTripsPage,
    this._buildOverview,
    this._getCurrentUserId,
    this._preferencesService,
  ) : super(
        const ClientTripsOverviewState(
          isLoading: false,
          isLoadingMore: false,
          hasMore: false,
          sections: <ClientTripSection>[],
          statusFilter: null,
          dateRange: null,
          sortOrder: SortOrder.descending,
          searchQuery: '',
          errorMessage: null,
        ),
      );

  final GetClientTripsPage _getClientTripsPage;
  final BuildClientTripOverview _buildOverview;
  final GetCurrentUserId _getCurrentUserId;
  final ListFiltersPreferencesService _preferencesService;

  static const int _pageSize = 20;
  static const String _prefsScope = 'clientTrips';

  String? _nextCursorTripId;
  final List<Trip> _loadedTrips = <Trip>[];

  Future<void> initialize() async {
    await _restoreFilters();
    await load();
  }

  Future<void> load() async {
    final clientId = _getCurrentUserId();
    if (clientId == null || clientId.isEmpty) {
      developer.log(
        'Cliente autenticado indisponível para viagens.',
        name: 'ClientTripsOverviewController',
      );
      state = state.copyWith(
        errorMessage: 'Não foi possível obter o cliente autenticado.',
      );
      return;
    }
    state = state.copyWith(
      isLoading: true,
      isLoadingMore: false,
      hasMore: false,
      errorMessage: null,
      sections: const <ClientTripSection>[],
    );
    _loadedTrips.clear();
    _nextCursorTripId = null;
    developer.log(
      'A carregar viagens do cliente com filtros.',
      name: 'ClientTripsOverviewController',
      error: {
        'status': state.statusFilter?.name,
        'sortOrder': state.sortOrder.name,
        'searchQueryLength': state.searchQuery.length,
      },
    );
    try {
      final page = await _getClientTripsPage(
        clientId: clientId,
        filter: ClientTripFilter(
          status: state.statusFilter,
          dateRange: state.dateRange,
          sortOrder: state.sortOrder,
        ),
        pageSize: _pageSize,
      );
      _loadedTrips.addAll(page.trips);
      _nextCursorTripId = page.nextCursorTripId;
      _applyClientSideFilters(hasMore: page.hasMore);
    } catch (error, stackTrace) {
      developer.log(
        'Erro ao carregar viagens: $error',
        name: 'ClientTripsOverviewController',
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
    final clientId = _getCurrentUserId();
    if (clientId == null || clientId.isEmpty) {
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
      final page = await _getClientTripsPage(
        clientId: clientId,
        filter: ClientTripFilter(
          status: state.statusFilter,
          dateRange: state.dateRange,
          sortOrder: state.sortOrder,
        ),
        cursorTripId: cursorTripId,
        pageSize: _pageSize,
      );
      _loadedTrips.addAll(page.trips);
      _nextCursorTripId = page.nextCursorTripId;
      _applyClientSideFilters(hasMore: page.hasMore, isLoadingMore: false);
    } catch (error, stackTrace) {
      developer.log(
        'Erro ao carregar mais viagens: $error',
        name: 'ClientTripsOverviewController',
        stackTrace: stackTrace,
      );
      state = state.copyWith(
        isLoadingMore: false,
      );
    }
  }

  Future<void> updateStatus(ClientTripStatus? status) async {
    developer.log(
      'A atualizar filtro de estado para $status.',
      name: 'ClientTripsOverviewController',
    );
    state = state.copyWith(
      statusFilter: status,
      clearStatusFilter: status == null,
      errorMessage: null,
    );
    await _persistFilters();
    await load();
  }

  Future<void> updateDateRange(TripDateRange? range) async {
    developer.log(
      'A atualizar intervalo de datas para ${range?.start} - ${range?.end}.',
      name: 'ClientTripsOverviewController',
    );
    state = state.copyWith(dateRange: range, errorMessage: null);
    await _persistFilters();
    await load();
  }

  Future<void> clearDateRange() async {
    developer.log(
      'A limpar intervalo de datas.',
      name: 'ClientTripsOverviewController',
    );
    state = state.copyWith(clearDateRange: true, errorMessage: null);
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
    _applyClientSideFilters();
    await _persistFilters();
  }

  Future<void> resetFilters() async {
    state = state.copyWith(
      clearStatusFilter: true,
      clearDateRange: true,
      sortOrder: SortOrder.descending,
      searchQuery: '',
      errorMessage: null,
    );
    await _preferencesService.clear(_prefsScope);
    await load();
  }

  void _applyClientSideFilters({bool? hasMore, bool? isLoadingMore}) {
    final query = _normalize(state.searchQuery);
    final filteredTrips = query.isEmpty
        ? _loadedTrips
        : _loadedTrips.where((trip) => _tripMatchesQuery(trip, query)).toList();

    final overview = _buildOverview(
      filteredTrips,
      sortOrder: state.sortOrder,
    );
    final sectionSummary = overview
        .map((section) => '${section.status.name}:${section.trips.length}')
        .join(', ');
    developer.log(
      'Viagens filtradas localmente: $sectionSummary.',
      name: 'ClientTripsOverviewController',
      error: {
        'queryLength': query.length,
        'resultCount': filteredTrips.length,
      },
    );

    state = state.copyWith(
      isLoading: false,
      isLoadingMore: isLoadingMore ?? false,
      hasMore: hasMore ?? state.hasMore,
      sections: overview,
      errorMessage: null,
    );
  }

  bool _tripMatchesQuery(Trip trip, String query) {
    final candidates = <String>[
      trip.id,
      trip.pickup.address,
      trip.destination.address,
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

  Future<void> _restoreFilters() async {
    final persisted = await _preferencesService.read(_prefsScope);
    if (persisted == null) {
      return;
    }
    final statusName = persisted['status'] as String?;
    final sortOrderName = persisted['sortOrder'] as String?;
    final searchQuery = persisted['searchQuery'] as String? ?? '';
    final startMs = persisted['dateStartMs'] as int?;
    final endMs = persisted['dateEndMs'] as int?;

    ClientTripStatus? status;
    if (statusName != null && statusName.trim().isNotEmpty) {
      status = ClientTripStatus.values.cast<ClientTripStatus?>().firstWhere(
        (value) => value?.name == statusName,
        orElse: () => null,
      );
    }
    final sortOrder = SortOrder.values.cast<SortOrder?>().firstWhere(
      (value) => value?.name == sortOrderName,
      orElse: () => SortOrder.descending,
    );
    final dateRange = (startMs != null && endMs != null)
        ? TripDateRange(
            start: DateTime.fromMillisecondsSinceEpoch(startMs),
            end: DateTime.fromMillisecondsSinceEpoch(endMs),
          )
        : null;

    state = state.copyWith(
      statusFilter: status,
      dateRange: dateRange,
      sortOrder: sortOrder,
      searchQuery: searchQuery,
      errorMessage: null,
    );
  }

  Future<void> _persistFilters() {
    return _preferencesService.write(_prefsScope, <String, dynamic>{
      'status': state.statusFilter?.name,
      'sortOrder': state.sortOrder.name,
      'searchQuery': state.searchQuery,
      'dateStartMs': state.dateRange?.start?.millisecondsSinceEpoch,
      'dateEndMs': state.dateRange?.end?.millisecondsSinceEpoch,
    });
  }
}

final clientTripsOverviewProvider =
    StateNotifierProvider.autoDispose<
      ClientTripsOverviewController,
      ClientTripsOverviewState
    >((ref) {
      return ClientTripsOverviewController(
        ref.watch(getClientTripsPageProvider),
        ref.watch(buildClientTripOverviewProvider),
        ref.watch(getCurrentUserIdProvider),
        ref.watch(listFiltersPreferencesServiceProvider),
      )..initialize();
    });
