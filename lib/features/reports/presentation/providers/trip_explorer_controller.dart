import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../trips/domain/entities/trip_state.dart';
import '../../application/providers/reports_domain_providers.dart';
import '../../domain/entities/report_date_range.dart';
import '../../domain/entities/report_debt_filter.dart';
import '../../domain/entities/report_relationship_scope.dart';
import '../../domain/entities/trip_explorer_page.dart';
import '../../domain/entities/trip_explorer_query.dart';
import '../../domain/entities/trip_explorer_record.dart';
import '../../domain/entities/trip_explorer_relationships.dart';
import '../../domain/usecases/get_trip_explorer_page.dart';

enum TripExplorerFailure {
  loadFailed,
}

class TripExplorerState {
  TripExplorerState({
    required this.isInitialized,
    required this.isLoading,
    required this.isLoadingMore,
    required this.hasMore,
    required this.dateRange,
    required this.searchText,
    required this.clientFilterText,
    required this.driverFilterText,
    required this.vehicleFilterText,
    required this.debtFilter,
    required this.tripStatus,
    required this.loadedRecords,
    required this.visibleRecords,
    required this.relationships,
    required this.failure,
  });

  factory TripExplorerState.initial() {
    return TripExplorerState(
      isInitialized: false,
      isLoading: false,
      isLoadingMore: false,
      hasMore: false,
      dateRange: DateTimeRange(
        start: DateTime.now().subtract(const Duration(days: 30)),
        end: DateTime.now(),
      ),
      searchText: '',
      clientFilterText: '',
      driverFilterText: '',
      vehicleFilterText: '',
      debtFilter: ReportDebtFilter.all,
      tripStatus: null,
      loadedRecords: const <TripExplorerRecord>[],
      visibleRecords: const <TripExplorerRecord>[],
      relationships: const TripExplorerRelationships.empty(),
      failure: null,
    );
  }

  final bool isInitialized;
  final bool isLoading;
  final bool isLoadingMore;
  final bool hasMore;
  final DateTimeRange dateRange;
  final String searchText;
  final String clientFilterText;
  final String driverFilterText;
  final String vehicleFilterText;
  final ReportDebtFilter debtFilter;
  final TripState? tripStatus;
  final List<TripExplorerRecord> loadedRecords;
  final List<TripExplorerRecord> visibleRecords;
  final TripExplorerRelationships relationships;
  final TripExplorerFailure? failure;

  bool get hasActiveFilters {
    final defaultStart = DateTime.now().subtract(const Duration(days: 30));
    final defaultEnd = DateTime.now();
    return !DateUtils.isSameDay(dateRange.start, defaultStart) ||
        !DateUtils.isSameDay(dateRange.end, defaultEnd) ||
        searchText.trim().isNotEmpty ||
        clientFilterText.trim().isNotEmpty ||
        driverFilterText.trim().isNotEmpty ||
        vehicleFilterText.trim().isNotEmpty ||
        debtFilter != ReportDebtFilter.all ||
        tripStatus != null;
  }

  TripExplorerState copyWith({
    bool? isInitialized,
    bool? isLoading,
    bool? isLoadingMore,
    bool? hasMore,
    DateTimeRange? dateRange,
    String? searchText,
    String? clientFilterText,
    String? driverFilterText,
    String? vehicleFilterText,
    ReportDebtFilter? debtFilter,
    TripState? tripStatus,
    bool clearTripStatus = false,
    List<TripExplorerRecord>? loadedRecords,
    List<TripExplorerRecord>? visibleRecords,
    TripExplorerRelationships? relationships,
    TripExplorerFailure? failure,
  }) {
    return TripExplorerState(
      isInitialized: isInitialized ?? this.isInitialized,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasMore: hasMore ?? this.hasMore,
      dateRange: dateRange ?? this.dateRange,
      searchText: searchText ?? this.searchText,
      clientFilterText: clientFilterText ?? this.clientFilterText,
      driverFilterText: driverFilterText ?? this.driverFilterText,
      vehicleFilterText: vehicleFilterText ?? this.vehicleFilterText,
      debtFilter: debtFilter ?? this.debtFilter,
      tripStatus: clearTripStatus ? null : tripStatus ?? this.tripStatus,
      loadedRecords: loadedRecords ?? this.loadedRecords,
      visibleRecords: visibleRecords ?? this.visibleRecords,
      relationships: relationships ?? this.relationships,
      failure: failure,
    );
  }
}

class TripExplorerController extends StateNotifier<TripExplorerState> {
  TripExplorerController(this._getTripExplorerPage)
    : super(TripExplorerState.initial());

  static const Duration _searchDebounceDuration = Duration(milliseconds: 350);

  final GetTripExplorerPage _getTripExplorerPage;

  Timer? _searchDebounce;
  TripExplorerCursor? _nextCursor;

  Future<void> initialize() async {
    if (state.isInitialized) {
      return;
    }
    state = state.copyWith(isInitialized: true);
    await load();
  }

  Future<void> load() async {
    developer.log(
      'A carregar explorador de viagens.',
      name: 'TripExplorerController',
    );
    state = state.copyWith(
      isLoading: true,
      isLoadingMore: false,
      hasMore: false,
      loadedRecords: const <TripExplorerRecord>[],
      visibleRecords: const <TripExplorerRecord>[],
      relationships: const TripExplorerRelationships.empty(),
      failure: null,
    );
    _nextCursor = null;
    try {
      final page = await _getTripExplorerPage(_buildQuery());
      _consumePage(
        page,
        replaceRecords: true,
        isLoadingMore: false,
      );
    } catch (error, stackTrace) {
      developer.log(
        'Falha ao carregar explorador de viagens.',
        name: 'TripExplorerController',
        error: error,
        stackTrace: stackTrace,
      );
      state = state.copyWith(
        isLoading: false,
        isLoadingMore: false,
        hasMore: false,
        failure: TripExplorerFailure.loadFailed,
      );
    }
  }

  Future<void> loadMore() async {
    if (state.isLoading || state.isLoadingMore || !state.hasMore) {
      return;
    }
    final cursor = _nextCursor;
    if (cursor == null) {
      state = state.copyWith(hasMore: false);
      return;
    }
    developer.log(
      'A carregar mais resultados do explorador.',
      name: 'TripExplorerController',
      error: {'cursor': cursor.documentId},
    );
    state = state.copyWith(isLoadingMore: true, failure: null);
    try {
      final page = await _getTripExplorerPage(_buildQuery(cursor: cursor));
      _consumePage(
        page,
        replaceRecords: false,
        isLoadingMore: false,
      );
    } catch (error, stackTrace) {
      developer.log(
        'Falha ao carregar mais resultados do explorador.',
        name: 'TripExplorerController',
        error: error,
        stackTrace: stackTrace,
      );
      state = state.copyWith(isLoadingMore: false);
    }
  }

  void updateSearchText(String value) {
    state = state.copyWith(searchText: value, failure: null);
    _searchDebounce?.cancel();
    _searchDebounce = Timer(_searchDebounceDuration, () {
      developer.log(
        'A aplicar pesquisa local do explorador.',
        name: 'TripExplorerController',
      );
      _applyLocalSearch();
    });
  }

  Future<void> applyStructuredFilters({
    required DateTimeRange dateRange,
    required String clientFilterText,
    required String driverFilterText,
    required String vehicleFilterText,
    required ReportDebtFilter debtFilter,
    TripState? tripStatus,
    bool clearTripStatus = false,
  }) async {
    state = state.copyWith(
      dateRange: dateRange,
      clientFilterText: clientFilterText,
      driverFilterText: driverFilterText,
      vehicleFilterText: vehicleFilterText,
      debtFilter: debtFilter,
      tripStatus: tripStatus,
      clearTripStatus: clearTripStatus,
      failure: null,
    );
    await load();
  }

  Future<void> resetFilters() async {
    state = TripExplorerState.initial().copyWith(isInitialized: true);
    await load();
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    super.dispose();
  }

  void _consumePage(
    TripExplorerPage page, {
    required bool replaceRecords,
    required bool isLoadingMore,
  }) {
    _nextCursor = page.nextCursor;
    final loadedRecords = replaceRecords
        ? page.records
        : <TripExplorerRecord>[...state.loadedRecords, ...page.records];
    state = state.copyWith(
      isLoading: false,
      isLoadingMore: isLoadingMore,
      hasMore: page.hasMore,
      loadedRecords: loadedRecords,
      failure: null,
    );
    _applyLocalSearch();
  }

  void _applyLocalSearch() {
    final normalizedSearch = _normalize(state.searchText);
    final visibleRecords = normalizedSearch.isEmpty
        ? state.loadedRecords
        : state.loadedRecords
              .where((record) {
                final values = <String>[
                  record.operational.tripId,
                  record.operational.pickupAddress,
                  record.operational.destinationAddress,
                  record.relational.clientId,
                  record.relational.clientName,
                  record.relational.driverId ?? '',
                  record.relational.driverName ?? '',
                  record.relational.vehicleId ?? '',
                  record.relational.vehicleName ?? '',
                  record.relational.vehiclePlate ?? '',
                ];
                return values.any(
                  (value) => _normalize(value).contains(normalizedSearch),
                );
              })
              .toList(growable: false);
    state = state.copyWith(
      visibleRecords: visibleRecords,
      relationships: _buildRelationships(visibleRecords),
    );
  }

  TripExplorerRelationships _buildRelationships(
    List<TripExplorerRecord> records,
  ) {
    if (records.isEmpty) {
      return const TripExplorerRelationships.empty();
    }
    return TripExplorerRelationships(
      scope: ReportRelationshipScope.loadedResults,
      clients: _buildTopCounts(
        records,
        selector: (record) => record.relational.clientName,
      ),
      drivers: _buildTopCounts(
        records,
        selector: (record) => record.relational.driverName ?? '',
      ),
      vehicles: _buildTopCounts(
        records,
        selector: (record) =>
            record.relational.vehiclePlate ??
            record.relational.vehicleName ??
            '',
      ),
      routes: _buildTopCounts(
        records,
        selector: (record) =>
            '${record.operational.pickupAddress} -> ${record.operational.destinationAddress}',
      ),
    );
  }

  List<TripExplorerRelationshipCount> _buildTopCounts(
    List<TripExplorerRecord> records, {
    required String Function(TripExplorerRecord record) selector,
  }) {
    final counts = <String, int>{};
    for (final record in records) {
      final label = selector(record).trim();
      if (label.isEmpty) {
        continue;
      }
      counts[label] = (counts[label] ?? 0) + 1;
    }
    final entries = counts.entries.toList(growable: false)
      ..sort((left, right) {
        final countCompare = right.value.compareTo(left.value);
        if (countCompare != 0) {
          return countCompare;
        }
        return left.key.compareTo(right.key);
      });
    return entries
        .take(4)
        .map(
          (entry) => TripExplorerRelationshipCount(
            label: entry.key,
            tripCount: entry.value,
          ),
        )
        .toList(growable: false);
  }

  TripExplorerQuery _buildQuery({TripExplorerCursor? cursor}) {
    return TripExplorerQuery(
      dateRange: ReportDateRange(
        start: state.dateRange.start,
        end: state.dateRange.end,
      ),
      clientFilterText: state.clientFilterText,
      driverFilterText: state.driverFilterText,
      vehicleFilterText: state.vehicleFilterText,
      debtFilter: state.debtFilter,
      tripStatus: state.tripStatus,
      cursor: cursor,
    );
  }

  String _normalize(String? value) {
    if (value == null) {
      return '';
    }
    return value.trim().toLowerCase();
  }
}

final tripExplorerControllerProvider =
    StateNotifierProvider<TripExplorerController, TripExplorerState>((ref) {
      return TripExplorerController(ref.watch(getTripExplorerPageProvider));
    });
