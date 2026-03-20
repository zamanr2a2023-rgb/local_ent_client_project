import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/domain/entities/sort_order.dart';
import '../../../../core/services/preferences/list_filters_preferences_service.dart';
import '../../../../core/services/providers/list_filters_preferences_service_provider.dart';
import '../../domain/entities/report_debt_filter.dart';
import '../../domain/entities/report_sort.dart';
import '../../domain/entities/report_type.dart';
import 'reports_filter_state.dart';

class ReportsFilterController extends StateNotifier<ReportsFilterState> {
  ReportsFilterController(this._preferencesService)
    : super(
        ReportsFilterState(
          type: ReportType.client,
          dateRange: DateTimeRange(
            start: DateTime.now().subtract(const Duration(days: 30)),
            end: DateTime.now(),
          ),
          debtFilter: ReportDebtFilter.all,
          searchText: '',
          clientSearchText: '',
          driverSearchText: '',
          vehicleSearchText: '',
          sortBy: ReportSortBy.totalCost,
          sortOrder: SortOrder.descending,
        ),
      );

  final ListFiltersPreferencesService _preferencesService;

  static const String _prefsScope = 'adminReports';

  Future<void> initialize() async {
    final persisted = await _preferencesService.read(_prefsScope);
    if (persisted == null) {
      return;
    }

    final typeName = persisted['type'] as String?;
    final debtFilterName = persisted['debtFilter'] as String?;
    final sortByName = persisted['sortBy'] as String?;
    final sortOrderName = persisted['sortOrder'] as String?;
    final searchText = persisted['searchText'] as String? ?? '';
    final clientSearchText = persisted['clientSearchText'] as String? ?? '';
    final driverSearchText = persisted['driverSearchText'] as String? ?? '';
    final vehicleSearchText = persisted['vehicleSearchText'] as String? ?? '';
    final startMs = persisted['dateStartMs'] as int?;
    final endMs = persisted['dateEndMs'] as int?;

    final type = ReportType.values.cast<ReportType?>().firstWhere(
      (value) => value?.name == typeName,
      orElse: () => ReportType.client,
    );
    final debtFilter = ReportDebtFilter.values
        .cast<ReportDebtFilter?>()
        .firstWhere(
          (value) => value?.name == debtFilterName,
          orElse: () => ReportDebtFilter.all,
        );
    final sortBy = ReportSortBy.values.cast<ReportSortBy?>().firstWhere(
      (value) => value?.name == sortByName,
      orElse: () => ReportSortBy.totalCost,
    );
    final sortOrder = SortOrder.values.cast<SortOrder?>().firstWhere(
      (value) => value?.name == sortOrderName,
      orElse: () => SortOrder.descending,
    );

    final dateRange = (startMs != null && endMs != null)
        ? DateTimeRange(
            start: DateTime.fromMillisecondsSinceEpoch(startMs),
            end: DateTime.fromMillisecondsSinceEpoch(endMs),
          )
        : state.dateRange;

    state = state.copyWith(
      type: type,
      debtFilter: debtFilter,
      searchText: searchText,
      clientSearchText: clientSearchText,
      driverSearchText: driverSearchText,
      vehicleSearchText: vehicleSearchText,
      sortBy: sortBy,
      sortOrder: sortOrder,
      dateRange: dateRange,
    );
  }

  void updateType(ReportType type) {
    developer.log(
      'A atualizar tipo de relatório para $type.',
      name: 'ReportsFilterController',
    );
    state = state.copyWith(type: type);
    unawaited(_persist());
  }

  void updateDateRange(DateTimeRange range) {
    developer.log(
      'A atualizar intervalo ${range.start} - ${range.end}.',
      name: 'ReportsFilterController',
    );
    state = state.copyWith(dateRange: range);
    unawaited(_persist());
  }

  void updateDebtFilter(ReportDebtFilter debtFilter) {
    developer.log(
      'A atualizar filtro de dívida para $debtFilter.',
      name: 'ReportsFilterController',
    );
    state = state.copyWith(debtFilter: debtFilter);
    unawaited(_persist());
  }

  void updateSearchText(String value) {
    developer.log(
      'A atualizar pesquisa global de relatórios.',
      name: 'ReportsFilterController',
    );
    state = state.copyWith(searchText: value);
    unawaited(_persist());
  }

  void updateClientSearchText(String value) {
    developer.log(
      'A atualizar pesquisa de cliente.',
      name: 'ReportsFilterController',
    );
    state = state.copyWith(clientSearchText: value);
    unawaited(_persist());
  }

  void updateDriverSearchText(String value) {
    developer.log(
      'A atualizar pesquisa de motorista.',
      name: 'ReportsFilterController',
    );
    state = state.copyWith(driverSearchText: value);
    unawaited(_persist());
  }

  void updateVehicleSearchText(String value) {
    developer.log(
      'A atualizar pesquisa de viatura.',
      name: 'ReportsFilterController',
    );
    state = state.copyWith(vehicleSearchText: value);
    unawaited(_persist());
  }

  void updateSortBy(ReportSortBy sortBy) {
    developer.log(
      'A atualizar ordenação de relatório para $sortBy.',
      name: 'ReportsFilterController',
    );
    state = state.copyWith(sortBy: sortBy);
    unawaited(_persist());
  }

  void updateSortOrder(SortOrder sortOrder) {
    developer.log(
      'A atualizar direção da ordenação para $sortOrder.',
      name: 'ReportsFilterController',
    );
    state = state.copyWith(sortOrder: sortOrder);
    unawaited(_persist());
  }

  void clearFilters() {
    state = ReportsFilterState(
      type: ReportType.client,
      dateRange: DateTimeRange(
        start: DateTime.now().subtract(const Duration(days: 30)),
        end: DateTime.now(),
      ),
      debtFilter: ReportDebtFilter.all,
      searchText: '',
      clientSearchText: '',
      driverSearchText: '',
      vehicleSearchText: '',
      sortBy: ReportSortBy.totalCost,
      sortOrder: SortOrder.descending,
    );
    unawaited(_preferencesService.clear(_prefsScope));
  }

  Future<void> _persist() {
    return _preferencesService.write(_prefsScope, <String, dynamic>{
      'type': state.type.name,
      'dateStartMs': state.dateRange.start.millisecondsSinceEpoch,
      'dateEndMs': state.dateRange.end.millisecondsSinceEpoch,
      'debtFilter': state.debtFilter.name,
      'searchText': state.searchText,
      'clientSearchText': state.clientSearchText,
      'driverSearchText': state.driverSearchText,
      'vehicleSearchText': state.vehicleSearchText,
      'sortBy': state.sortBy.name,
      'sortOrder': state.sortOrder.name,
    });
  }
}

final reportsFilterProvider =
    StateNotifierProvider<ReportsFilterController, ReportsFilterState>((ref) {
      return ReportsFilterController(
        ref.watch(listFiltersPreferencesServiceProvider),
      )..initialize();
    });
