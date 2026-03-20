import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../trips/domain/entities/trip_state.dart';
import '../../application/providers/reports_domain_providers.dart';
import '../../domain/entities/report_date_range.dart';
import '../../domain/entities/report_debt_filter.dart';
import '../../domain/entities/report_relationship_scope.dart';
import '../../domain/entities/trip_explorer_query.dart';
import '../../domain/entities/trip_explorer_record.dart';
import '../../domain/entities/trip_explorer_relationships.dart';
import '../../domain/usecases/get_trip_explorer_dataset.dart';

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
    required this.exactClientId,
    required this.exactDriverId,
    required this.exactVehicleId,
    required this.clientFilterText,
    required this.driverFilterText,
    required this.vehicleFilterText,
    required this.debtFilter,
    required this.tripStatus,
    required this.loadedRecords,
    required this.visibleRecords,
    required this.relationships,
    required this.isDatasetComplete,
    required this.generatedAt,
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
      exactClientId: null,
      exactDriverId: null,
      exactVehicleId: null,
      clientFilterText: '',
      driverFilterText: '',
      vehicleFilterText: '',
      debtFilter: ReportDebtFilter.all,
      tripStatus: null,
      loadedRecords: const <TripExplorerRecord>[],
      visibleRecords: const <TripExplorerRecord>[],
      relationships: const TripExplorerRelationships.empty(),
      isDatasetComplete: true,
      generatedAt: null,
      failure: null,
    );
  }

  final bool isInitialized;
  final bool isLoading;
  final bool isLoadingMore;
  final bool hasMore;
  final DateTimeRange dateRange;
  final String searchText;
  final String? exactClientId;
  final String? exactDriverId;
  final String? exactVehicleId;
  final String clientFilterText;
  final String driverFilterText;
  final String vehicleFilterText;
  final ReportDebtFilter debtFilter;
  final TripState? tripStatus;
  final List<TripExplorerRecord> loadedRecords;
  final List<TripExplorerRecord> visibleRecords;
  final TripExplorerRelationships relationships;
  final bool isDatasetComplete;
  final DateTime? generatedAt;
  final TripExplorerFailure? failure;

  bool get hasActiveFilters {
    final defaultStart = DateTime.now().subtract(const Duration(days: 30));
    final defaultEnd = DateTime.now();
    return !DateUtils.isSameDay(dateRange.start, defaultStart) ||
        !DateUtils.isSameDay(dateRange.end, defaultEnd) ||
        searchText.trim().isNotEmpty ||
        (exactClientId?.trim().isNotEmpty ?? false) ||
        (exactDriverId?.trim().isNotEmpty ?? false) ||
        (exactVehicleId?.trim().isNotEmpty ?? false) ||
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
    String? exactClientId,
    bool clearExactClientId = false,
    String? exactDriverId,
    bool clearExactDriverId = false,
    String? exactVehicleId,
    bool clearExactVehicleId = false,
    String? clientFilterText,
    String? driverFilterText,
    String? vehicleFilterText,
    ReportDebtFilter? debtFilter,
    TripState? tripStatus,
    bool clearTripStatus = false,
    List<TripExplorerRecord>? loadedRecords,
    List<TripExplorerRecord>? visibleRecords,
    TripExplorerRelationships? relationships,
    bool? isDatasetComplete,
    DateTime? generatedAt,
    bool clearGeneratedAt = false,
    TripExplorerFailure? failure,
  }) {
    return TripExplorerState(
      isInitialized: isInitialized ?? this.isInitialized,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasMore: hasMore ?? this.hasMore,
      dateRange: dateRange ?? this.dateRange,
      searchText: searchText ?? this.searchText,
      exactClientId: clearExactClientId
          ? null
          : exactClientId ?? this.exactClientId,
      exactDriverId: clearExactDriverId
          ? null
          : exactDriverId ?? this.exactDriverId,
      exactVehicleId: clearExactVehicleId
          ? null
          : exactVehicleId ?? this.exactVehicleId,
      clientFilterText: clientFilterText ?? this.clientFilterText,
      driverFilterText: driverFilterText ?? this.driverFilterText,
      vehicleFilterText: vehicleFilterText ?? this.vehicleFilterText,
      debtFilter: debtFilter ?? this.debtFilter,
      tripStatus: clearTripStatus ? null : tripStatus ?? this.tripStatus,
      loadedRecords: loadedRecords ?? this.loadedRecords,
      visibleRecords: visibleRecords ?? this.visibleRecords,
      relationships: relationships ?? this.relationships,
      isDatasetComplete: isDatasetComplete ?? this.isDatasetComplete,
      generatedAt: clearGeneratedAt ? null : generatedAt ?? this.generatedAt,
      failure: failure,
    );
  }
}

class TripExplorerController extends StateNotifier<TripExplorerState> {
  TripExplorerController(this._getTripExplorerDataset)
    : super(TripExplorerState.initial());

  static const int maxDatasetRecords = 5000;
  static const Duration _searchDebounceDuration = Duration(milliseconds: 350);

  final GetTripExplorerDataset _getTripExplorerDataset;

  Timer? _searchDebounce;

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
      isDatasetComplete: true,
      clearGeneratedAt: true,
      failure: null,
    );
    try {
      final dataset = await _getTripExplorerDataset(
        _buildQuery(),
        maxRecords: maxDatasetRecords,
      );
      state = state.copyWith(
        isLoading: false,
        isLoadingMore: false,
        hasMore: false,
        loadedRecords: dataset.records,
        visibleRecords: dataset.records,
        relationships: _buildRelationships(dataset.records),
        isDatasetComplete: dataset.isComplete,
        generatedAt: DateTime.now(),
        failure: null,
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
    developer.log(
      'loadMore ignorado: o panorama operacional usa dataset local completo.',
      name: 'TripExplorerController',
    );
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
    String? exactClientId,
    bool clearExactClientId = false,
    String? exactDriverId,
    bool clearExactDriverId = false,
    String? exactVehicleId,
    bool clearExactVehicleId = false,
    required String clientFilterText,
    required String driverFilterText,
    required String vehicleFilterText,
    required ReportDebtFilter debtFilter,
    TripState? tripStatus,
    bool clearTripStatus = false,
  }) async {
    state = state.copyWith(
      dateRange: dateRange,
      exactClientId: exactClientId,
      clearExactClientId: clearExactClientId,
      exactDriverId: exactDriverId,
      clearExactDriverId: clearExactDriverId,
      exactVehicleId: exactVehicleId,
      clearExactVehicleId: clearExactVehicleId,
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

  TripExplorerQuery _buildQuery() {
    return TripExplorerQuery(
      dateRange: ReportDateRange(
        start: state.dateRange.start,
        end: state.dateRange.end,
      ),
      exactClientId: state.exactClientId,
      exactDriverId: state.exactDriverId,
      exactVehicleId: state.exactVehicleId,
      clientFilterText: state.clientFilterText,
      driverFilterText: state.driverFilterText,
      vehicleFilterText: state.vehicleFilterText,
      debtFilter: state.debtFilter,
      tripStatus: state.tripStatus,
      pageSize: TripExplorerQuery.maxPageSize,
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
      return TripExplorerController(ref.watch(getTripExplorerDatasetProvider));
    });
