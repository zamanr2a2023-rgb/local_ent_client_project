import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers/reports_domain_providers.dart';
import '../../domain/entities/client_statement_dataset.dart';
import '../../domain/entities/client_statement_entry.dart';
import '../../domain/entities/client_statement_query.dart';
import '../../domain/entities/client_statement_reconciliation.dart';
import '../../domain/entities/report_date_range.dart';
import '../../domain/usecases/get_client_statement_dataset.dart';
import '../../domain/usecases/get_client_statement_reconciliation.dart';

enum ClientStatementFailure {
  loadFailed,
}

class ClientStatementState {
  ClientStatementState({
    required this.isInitialized,
    required this.isLoading,
    required this.isLoadingMore,
    required this.hasMore,
    required this.dateRange,
    required this.searchText,
    required this.movementFilter,
    required this.selectedClientId,
    required this.selectedClientName,
    required this.loadedEntries,
    required this.visibleEntries,
    required this.reconciliation,
    required this.isDatasetComplete,
    required this.generatedAt,
    required this.failure,
  });

  factory ClientStatementState.initial() {
    return ClientStatementState(
      isInitialized: false,
      isLoading: false,
      isLoadingMore: false,
      hasMore: false,
      dateRange: DateTimeRange(
        start: DateTime.now().subtract(const Duration(days: 30)),
        end: DateTime.now(),
      ),
      searchText: '',
      movementFilter: ClientStatementMovementFilter.all,
      selectedClientId: null,
      selectedClientName: null,
      loadedEntries: const <ClientStatementEntry>[],
      visibleEntries: const <ClientStatementEntry>[],
      reconciliation: null,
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
  final ClientStatementMovementFilter movementFilter;
  final String? selectedClientId;
  final String? selectedClientName;
  final List<ClientStatementEntry> loadedEntries;
  final List<ClientStatementEntry> visibleEntries;
  final ClientStatementReconciliation? reconciliation;
  final bool isDatasetComplete;
  final DateTime? generatedAt;
  final ClientStatementFailure? failure;

  bool get hasSelectedClient =>
      selectedClientId != null && selectedClientId!.trim().isNotEmpty;

  bool get hasActiveFilters {
    final defaultStart = DateTime.now().subtract(const Duration(days: 30));
    final defaultEnd = DateTime.now();
    return !DateUtils.isSameDay(dateRange.start, defaultStart) ||
        !DateUtils.isSameDay(dateRange.end, defaultEnd) ||
        searchText.trim().isNotEmpty ||
        movementFilter != ClientStatementMovementFilter.all;
  }

  ClientStatementState copyWith({
    bool? isInitialized,
    bool? isLoading,
    bool? isLoadingMore,
    bool? hasMore,
    DateTimeRange? dateRange,
    String? searchText,
    ClientStatementMovementFilter? movementFilter,
    String? selectedClientId,
    bool clearSelectedClientId = false,
    String? selectedClientName,
    bool clearSelectedClientName = false,
    List<ClientStatementEntry>? loadedEntries,
    List<ClientStatementEntry>? visibleEntries,
    ClientStatementReconciliation? reconciliation,
    bool clearReconciliation = false,
    bool? isDatasetComplete,
    DateTime? generatedAt,
    bool clearGeneratedAt = false,
    ClientStatementFailure? failure,
  }) {
    return ClientStatementState(
      isInitialized: isInitialized ?? this.isInitialized,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasMore: hasMore ?? this.hasMore,
      dateRange: dateRange ?? this.dateRange,
      searchText: searchText ?? this.searchText,
      movementFilter: movementFilter ?? this.movementFilter,
      selectedClientId: clearSelectedClientId
          ? null
          : selectedClientId ?? this.selectedClientId,
      selectedClientName: clearSelectedClientName
          ? null
          : selectedClientName ?? this.selectedClientName,
      loadedEntries: loadedEntries ?? this.loadedEntries,
      visibleEntries: visibleEntries ?? this.visibleEntries,
      reconciliation: clearReconciliation
          ? null
          : reconciliation ?? this.reconciliation,
      isDatasetComplete: isDatasetComplete ?? this.isDatasetComplete,
      generatedAt: clearGeneratedAt ? null : generatedAt ?? this.generatedAt,
      failure: failure,
    );
  }
}

class ClientStatementController extends StateNotifier<ClientStatementState> {
  ClientStatementController(
    this._getClientStatementDataset,
    this._getClientStatementReconciliation,
  ) : super(ClientStatementState.initial());

  static const int maxDatasetRecords = 5000;
  static const Duration _searchDebounceDuration = Duration(milliseconds: 350);

  final GetClientStatementDataset _getClientStatementDataset;
  final GetClientStatementReconciliation _getClientStatementReconciliation;

  Timer? _searchDebounce;

  Future<void> initialize() async {
    if (state.isInitialized) {
      return;
    }
    state = state.copyWith(isInitialized: true);
  }

  Future<void> selectClient({
    required String clientId,
    required String clientName,
  }) async {
    state = state.copyWith(
      selectedClientId: clientId,
      selectedClientName: clientName,
      failure: null,
    );
    await load();
  }

  Future<void> clearSelectedClient() async {
    state = state.copyWith(
      clearSelectedClientId: true,
      clearSelectedClientName: true,
      loadedEntries: const <ClientStatementEntry>[],
      visibleEntries: const <ClientStatementEntry>[],
      hasMore: false,
      clearReconciliation: true,
      isDatasetComplete: true,
      clearGeneratedAt: true,
      failure: null,
    );
  }

  Future<void> load() async {
    if (!state.hasSelectedClient) {
      return;
    }
    developer.log(
      'A carregar extrato do cliente.',
      name: 'ClientStatementController',
      error: {'clientId': state.selectedClientId},
    );
    state = state.copyWith(
      isLoading: true,
      isLoadingMore: false,
      hasMore: false,
      loadedEntries: const <ClientStatementEntry>[],
      visibleEntries: const <ClientStatementEntry>[],
      clearReconciliation: true,
      isDatasetComplete: true,
      clearGeneratedAt: true,
      failure: null,
    );
    try {
      final clientId = state.selectedClientId!;
      final datasetFuture = _getClientStatementDataset(
        _buildQuery(),
        maxRecords: maxDatasetRecords,
      );
      final reconciliationFuture = _getClientStatementReconciliation(
        clientId: clientId,
        periodStart: state.dateRange.start,
        periodEnd: state.dateRange.end,
      );
      final results = await Future.wait<Object>([
        datasetFuture,
        reconciliationFuture,
      ]);
      final dataset = results[0] as ClientStatementDataset;
      state = state.copyWith(
        isLoading: false,
        isLoadingMore: false,
        hasMore: false,
        loadedEntries: dataset.entries,
        visibleEntries: dataset.entries,
        reconciliation: results[1] as ClientStatementReconciliation,
        isDatasetComplete: dataset.isComplete,
        generatedAt: DateTime.now(),
        failure: null,
      );
    } catch (error, stackTrace) {
      developer.log(
        'Falha ao carregar extrato do cliente.',
        name: 'ClientStatementController',
        error: error,
        stackTrace: stackTrace,
      );
      state = state.copyWith(
        isLoading: false,
        isLoadingMore: false,
        hasMore: false,
        failure: ClientStatementFailure.loadFailed,
      );
    }
  }

  Future<void> loadMore() async {
    developer.log(
      'loadMore ignorado: o extrato do cliente usa dataset local completo.',
      name: 'ClientStatementController',
    );
  }

  void updateSearchText(String value) {
    state = state.copyWith(searchText: value, failure: null);
    _searchDebounce?.cancel();
    _searchDebounce = Timer(_searchDebounceDuration, () {
      developer.log(
        'A aplicar pesquisa local do extrato.',
        name: 'ClientStatementController',
      );
      _applyLocalSearch();
    });
  }

  Future<void> applyFilters({
    required DateTimeRange dateRange,
    required ClientStatementMovementFilter movementFilter,
  }) async {
    state = state.copyWith(
      dateRange: dateRange,
      movementFilter: movementFilter,
      failure: null,
    );
    await load();
  }

  Future<void> resetFilters() async {
    state = state.copyWith(
      dateRange: DateTimeRange(
        start: DateTime.now().subtract(const Duration(days: 30)),
        end: DateTime.now(),
      ),
      searchText: '',
      movementFilter: ClientStatementMovementFilter.all,
      failure: null,
    );
    await load();
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    super.dispose();
  }

  void _applyLocalSearch() {
    final normalizedSearch = _normalize(state.searchText);
    final visibleEntries = normalizedSearch.isEmpty
        ? state.loadedEntries
        : state.loadedEntries
              .where((entry) {
                final values = <String>[
                  entry.operational.entryId,
                  entry.operational.reason,
                  entry.relational.clientId,
                  entry.relational.clientName,
                  entry.relational.tripId ?? '',
                  entry.relational.driverId ?? '',
                  entry.relational.driverName ?? '',
                  entry.relational.vehicleId ?? '',
                  entry.relational.vehicleName ?? '',
                  entry.relational.pickupAddress ?? '',
                  entry.relational.destinationAddress ?? '',
                  entry.audit.adminId ?? '',
                  entry.audit.adminName ?? '',
                  entry.audit.referenceLabel ?? '',
                ];
                return values.any(
                  (value) => _normalize(value).contains(normalizedSearch),
                );
              })
              .toList(growable: false);
    state = state.copyWith(visibleEntries: visibleEntries);
  }

  ClientStatementQuery _buildQuery() {
    return ClientStatementQuery(
      clientId: state.selectedClientId!,
      dateRange: ReportDateRange(
        start: state.dateRange.start,
        end: state.dateRange.end,
      ),
      movementFilter: state.movementFilter,
      pageSize: ClientStatementQuery.maxPageSize,
    );
  }

  String _normalize(String? value) {
    if (value == null) {
      return '';
    }
    return value.trim().toLowerCase();
  }
}

final clientStatementControllerProvider =
    StateNotifierProvider<ClientStatementController, ClientStatementState>((
      ref,
    ) {
      return ClientStatementController(
        ref.watch(getClientStatementDatasetProvider),
        ref.watch(getClientStatementReconciliationProvider),
      );
    });
