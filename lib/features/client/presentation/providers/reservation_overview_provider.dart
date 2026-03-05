import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/domain/entities/sort_order.dart';
import '../../../../core/services/preferences/list_filters_preferences_service.dart';
import '../../../../core/services/providers/list_filters_preferences_service_provider.dart';
import '../../../auth/application/providers/auth_domain_providers.dart';
import '../../../auth/domain/usecases/get_current_user_id.dart';
import '../../../trips/application/providers/reservation_domain_providers.dart';
import '../../../trips/domain/entities/client_reservation_filter.dart';
import '../../../trips/domain/entities/reservation_overview.dart';
import '../../../trips/domain/entities/reservation_status.dart';
import '../../../trips/domain/entities/trip_date_range.dart';
import '../../../trips/domain/exceptions/reservation_fetch_exceptions.dart';
import '../../../trips/domain/usecases/build_reservation_overview.dart';
import '../../../trips/domain/usecases/get_client_reservations.dart';

class ReservationOverviewState {
  const ReservationOverviewState({
    required this.isLoading,
    required this.upcoming,
    required this.past,
    required this.scope,
    required this.status,
    required this.dateRange,
    required this.weekday,
    required this.sortOrder,
    required this.searchQuery,
    required this.errorMessage,
  });

  final bool isLoading;
  final List<ReservationOverview> upcoming;
  final List<ReservationOverview> past;
  final ClientReservationScopeFilter scope;
  final ReservationStatus? status;
  final TripDateRange? dateRange;
  final int? weekday;
  final SortOrder sortOrder;
  final String searchQuery;
  final String? errorMessage;

  bool get hasActiveFilters {
    return scope != ClientReservationScopeFilter.all ||
        status != null ||
        dateRange != null ||
        weekday != null ||
        searchQuery.trim().isNotEmpty ||
        sortOrder == SortOrder.descending;
  }

  ReservationOverviewState copyWith({
    bool? isLoading,
    List<ReservationOverview>? upcoming,
    List<ReservationOverview>? past,
    ClientReservationScopeFilter? scope,
    ReservationStatus? status,
    TripDateRange? dateRange,
    int? weekday,
    SortOrder? sortOrder,
    String? searchQuery,
    String? errorMessage,
    bool clearStatus = false,
    bool clearDateRange = false,
    bool clearWeekday = false,
  }) {
    return ReservationOverviewState(
      isLoading: isLoading ?? this.isLoading,
      upcoming: upcoming ?? this.upcoming,
      past: past ?? this.past,
      scope: scope ?? this.scope,
      status: clearStatus ? null : status ?? this.status,
      dateRange: clearDateRange ? null : dateRange ?? this.dateRange,
      weekday: clearWeekday ? null : weekday ?? this.weekday,
      sortOrder: sortOrder ?? this.sortOrder,
      searchQuery: searchQuery ?? this.searchQuery,
      errorMessage: errorMessage,
    );
  }
}

class ReservationOverviewController
    extends StateNotifier<ReservationOverviewState> {
  ReservationOverviewController(
    this._getClientReservations,
    this._buildOverview,
    this._getCurrentUserId,
    this._preferencesService,
  ) : super(
        const ReservationOverviewState(
          isLoading: false,
          upcoming: <ReservationOverview>[],
          past: <ReservationOverview>[],
          scope: ClientReservationScopeFilter.all,
          status: null,
          dateRange: null,
          weekday: null,
          sortOrder: SortOrder.ascending,
          searchQuery: '',
          errorMessage: null,
        ),
      );

  final GetClientReservations _getClientReservations;
  final BuildReservationOverview _buildOverview;
  final GetCurrentUserId _getCurrentUserId;
  final ListFiltersPreferencesService _preferencesService;
  List<ReservationOverview> _lastUpcoming = const <ReservationOverview>[];
  List<ReservationOverview> _lastPast = const <ReservationOverview>[];

  static const String _prefsScope = 'clientReservations';

  Future<void> initialize() async {
    await _restoreFilters();
    await load();
  }

  Future<void> load() async {
    final clientId = _getCurrentUserId();
    if (clientId == null || clientId.isEmpty) {
      developer.log(
        'Cliente autenticado indisponível para reservas.',
        name: 'ReservationOverviewController',
      );
      state = state.copyWith(
        errorMessage: 'Não foi possível obter o cliente autenticado.',
      );
      return;
    }
    state = state.copyWith(isLoading: true, errorMessage: null);
    developer.log(
      'A carregar reservas do cliente com filtros.',
      name: 'ReservationOverviewController',
    );
    try {
      final reservations = await _getClientReservations(
        clientId,
        filter: ClientReservationFilter(
          dateRange: state.dateRange,
          status: state.status,
          scope: state.scope,
          sortOrder: state.sortOrder,
        ),
      );
      final overview = _buildOverview(reservations);
      _lastUpcoming = overview.upcoming;
      _lastPast = overview.past;
      _applyLocalFilters(
        upcoming: _lastUpcoming,
        past: _lastPast,
      );
    } catch (error, stackTrace) {
      developer.log(
        'Erro ao carregar reservas: $error',
        name: 'ReservationOverviewController',
        stackTrace: stackTrace,
      );
      final message = switch (error) {
        ReservationAccessDeniedException() =>
          'Não tem permissões para ver as reservas. Contacte o suporte.',
        ReservationFetchFailedException() =>
          'Não foi possível carregar as reservas.',
        _ => 'Não foi possível carregar as reservas.',
      };
      state = state.copyWith(
        isLoading: false,
        errorMessage: message,
      );
    }
  }

  Future<void> updateScope(ClientReservationScopeFilter scope) async {
    state = state.copyWith(scope: scope, errorMessage: null);
    await _persistFilters();
    await load();
  }

  Future<void> updateStatus(ReservationStatus? status) async {
    state = state.copyWith(
      status: status,
      clearStatus: status == null,
      errorMessage: null,
    );
    await _persistFilters();
    await load();
  }

  Future<void> updateDateRange(TripDateRange? range) async {
    state = state.copyWith(dateRange: range, errorMessage: null);
    await _persistFilters();
    await load();
  }

  Future<void> clearDateRange() async {
    state = state.copyWith(clearDateRange: true, errorMessage: null);
    await _persistFilters();
    await load();
  }

  Future<void> updateWeekday(int? weekday) async {
    state = state.copyWith(
      weekday: weekday,
      clearWeekday: weekday == null,
      errorMessage: null,
    );
    await _persistFilters();
    await load();
  }

  Future<void> applyAdvancedFilters({
    required ReservationStatus? status,
    required TripDateRange? dateRange,
    required int? weekday,
  }) async {
    state = state.copyWith(
      status: status,
      clearStatus: status == null,
      dateRange: dateRange,
      clearDateRange: dateRange == null,
      weekday: weekday,
      clearWeekday: weekday == null,
      errorMessage: null,
    );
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
    await _persistFilters();
    _applyLocalFilters(upcoming: _lastUpcoming, past: _lastPast);
  }

  Future<void> resetFilters() async {
    state = state.copyWith(
      scope: ClientReservationScopeFilter.all,
      clearStatus: true,
      clearDateRange: true,
      clearWeekday: true,
      sortOrder: SortOrder.ascending,
      searchQuery: '',
      errorMessage: null,
    );
    await _preferencesService.clear(_prefsScope);
    await load();
  }

  void _applyLocalFilters({
    required List<ReservationOverview> upcoming,
    required List<ReservationOverview> past,
  }) {
    final query = _normalize(state.searchQuery);
    final filteredUpcoming = upcoming
        .where((item) => _matches(item, query))
        .where((item) => _matchesWeekday(item))
        .toList(growable: false);
    final filteredPast = past
        .where((item) => _matches(item, query))
        .where((item) => _matchesWeekday(item))
        .toList(growable: false);

    final scopedUpcoming = state.scope == ClientReservationScopeFilter.past
        ? const <ReservationOverview>[]
        : filteredUpcoming;
    final scopedPast = state.scope == ClientReservationScopeFilter.upcoming
        ? const <ReservationOverview>[]
        : filteredPast;

    state = state.copyWith(
      isLoading: false,
      upcoming: scopedUpcoming,
      past: scopedPast,
      errorMessage: null,
    );
  }

  bool _matches(ReservationOverview overview, String query) {
    if (query.isEmpty) {
      return true;
    }
    final reservation = overview.reservation;
    final candidates = <String>[
      reservation.id,
      reservation.pickup.address,
      reservation.destination.address,
      reservation.transportType.name,
      reservation.recurrence?.seriesName ?? '',
    ];
    return candidates.any((value) => _normalize(value).contains(query));
  }

  bool _matchesWeekday(ReservationOverview overview) {
    final selectedWeekday = state.weekday;
    if (selectedWeekday == null) {
      return true;
    }
    return overview.reservation.scheduledAt.weekday == selectedWeekday;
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

    final scopeName = persisted['scope'] as String?;
    final statusName = persisted['status'] as String?;
    final sortOrderName = persisted['sortOrder'] as String?;
    final searchQuery = persisted['searchQuery'] as String? ?? '';
    final weekday = persisted['weekday'] as int?;
    final startMs = persisted['dateStartMs'] as int?;
    final endMs = persisted['dateEndMs'] as int?;

    final scope = ClientReservationScopeFilter.values
        .cast<ClientReservationScopeFilter?>()
        .firstWhere(
          (value) => value?.name == scopeName,
          orElse: () => ClientReservationScopeFilter.all,
        );
    final status = ReservationStatus.values
        .cast<ReservationStatus?>()
        .firstWhere(
          (value) => value?.name == statusName,
          orElse: () => null,
        );
    final sortOrder = SortOrder.values.cast<SortOrder?>().firstWhere(
      (value) => value?.name == sortOrderName,
      orElse: () => SortOrder.ascending,
    );
    final dateRange = (startMs != null && endMs != null)
        ? TripDateRange(
            start: DateTime.fromMillisecondsSinceEpoch(startMs),
            end: DateTime.fromMillisecondsSinceEpoch(endMs),
          )
        : null;

    state = state.copyWith(
      scope: scope,
      status: status,
      sortOrder: sortOrder,
      searchQuery: searchQuery,
      weekday: weekday,
      dateRange: dateRange,
      errorMessage: null,
    );
  }

  Future<void> _persistFilters() {
    return _preferencesService.write(_prefsScope, <String, dynamic>{
      'scope': state.scope.name,
      'status': state.status?.name,
      'sortOrder': state.sortOrder.name,
      'searchQuery': state.searchQuery,
      'weekday': state.weekday,
      'dateStartMs': state.dateRange?.start?.millisecondsSinceEpoch,
      'dateEndMs': state.dateRange?.end?.millisecondsSinceEpoch,
    });
  }
}

final reservationOverviewProvider =
    StateNotifierProvider.autoDispose<
      ReservationOverviewController,
      ReservationOverviewState
    >((ref) {
      return ReservationOverviewController(
        ref.watch(getClientReservationsProvider),
        ref.watch(buildReservationOverviewProvider),
        ref.watch(getCurrentUserIdProvider),
        ref.watch(listFiltersPreferencesServiceProvider),
      )..initialize();
    });
