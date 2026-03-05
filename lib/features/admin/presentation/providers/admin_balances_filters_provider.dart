import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/preferences/list_filters_preferences_service.dart';
import '../../../../core/services/providers/list_filters_preferences_service_provider.dart';

enum AdminBalancesRiskFilter { all, negative, overLimit }

enum AdminBalancesClientStatusFilter { all, active, inactive }

enum AdminBalancesSortOption {
  nameAscending,
  nameDescending,
  balanceAscending,
  balanceDescending,
}

class AdminBalancesFiltersState {
  const AdminBalancesFiltersState({
    required this.searchQuery,
    required this.risk,
    required this.clientStatus,
    required this.sort,
  });

  final String searchQuery;
  final AdminBalancesRiskFilter risk;
  final AdminBalancesClientStatusFilter clientStatus;
  final AdminBalancesSortOption sort;

  bool get hasActiveFilters {
    return searchQuery.trim().isNotEmpty ||
        risk != AdminBalancesRiskFilter.all ||
        clientStatus != AdminBalancesClientStatusFilter.all ||
        sort != AdminBalancesSortOption.nameAscending;
  }

  AdminBalancesFiltersState copyWith({
    String? searchQuery,
    AdminBalancesRiskFilter? risk,
    AdminBalancesClientStatusFilter? clientStatus,
    AdminBalancesSortOption? sort,
  }) {
    return AdminBalancesFiltersState(
      searchQuery: searchQuery ?? this.searchQuery,
      risk: risk ?? this.risk,
      clientStatus: clientStatus ?? this.clientStatus,
      sort: sort ?? this.sort,
    );
  }
}

final adminBalancesFiltersProvider =
    StateNotifierProvider<
      AdminBalancesFiltersController,
      AdminBalancesFiltersState
    >((ref) {
      return AdminBalancesFiltersController(
        ref.watch(listFiltersPreferencesServiceProvider),
      )..initialize();
    });

class AdminBalancesFiltersController
    extends StateNotifier<AdminBalancesFiltersState> {
  AdminBalancesFiltersController(this._preferencesService)
    : super(
        const AdminBalancesFiltersState(
          searchQuery: '',
          risk: AdminBalancesRiskFilter.all,
          clientStatus: AdminBalancesClientStatusFilter.all,
          sort: AdminBalancesSortOption.nameAscending,
        ),
      );

  static const String _prefsScope = 'adminBalances';

  final ListFiltersPreferencesService _preferencesService;

  Future<void> initialize() async {
    final persisted = await _preferencesService.read(_prefsScope);
    if (persisted == null) {
      return;
    }
    final searchQuery = persisted['searchQuery'] as String? ?? '';
    final riskName = persisted['risk'] as String?;
    final statusName = persisted['clientStatus'] as String?;
    final sortName = persisted['sort'] as String?;

    state = state.copyWith(
      searchQuery: searchQuery,
      risk: AdminBalancesRiskFilter.values
          .cast<AdminBalancesRiskFilter?>()
          .firstWhere(
            (value) => value?.name == riskName,
            orElse: () => AdminBalancesRiskFilter.all,
          ),
      clientStatus: AdminBalancesClientStatusFilter.values
          .cast<AdminBalancesClientStatusFilter?>()
          .firstWhere(
            (value) => value?.name == statusName,
            orElse: () => AdminBalancesClientStatusFilter.all,
          ),
      sort: AdminBalancesSortOption.values
          .cast<AdminBalancesSortOption?>()
          .firstWhere(
            (value) => value?.name == sortName,
            orElse: () => AdminBalancesSortOption.nameAscending,
          ),
    );
  }

  void updateSearchQuery(String searchQuery) {
    state = state.copyWith(searchQuery: searchQuery);
    unawaited(_persist());
  }

  void updateRisk(AdminBalancesRiskFilter risk) {
    developer.log(
      'A atualizar filtro de risco de saldo para ${risk.name}.',
      name: 'AdminBalancesFiltersController',
    );
    state = state.copyWith(risk: risk);
    unawaited(_persist());
  }

  void updateClientStatus(AdminBalancesClientStatusFilter status) {
    developer.log(
      'A atualizar filtro de estado do cliente para ${status.name}.',
      name: 'AdminBalancesFiltersController',
    );
    state = state.copyWith(clientStatus: status);
    unawaited(_persist());
  }

  void updateSort(AdminBalancesSortOption sort) {
    developer.log(
      'A atualizar ordenação de saldos para ${sort.name}.',
      name: 'AdminBalancesFiltersController',
    );
    state = state.copyWith(sort: sort);
    unawaited(_persist());
  }

  void reset() {
    state = const AdminBalancesFiltersState(
      searchQuery: '',
      risk: AdminBalancesRiskFilter.all,
      clientStatus: AdminBalancesClientStatusFilter.all,
      sort: AdminBalancesSortOption.nameAscending,
    );
    unawaited(_preferencesService.clear(_prefsScope));
  }

  Future<void> _persist() {
    return _preferencesService.write(_prefsScope, <String, dynamic>{
      'searchQuery': state.searchQuery,
      'risk': state.risk.name,
      'clientStatus': state.clientStatus.name,
      'sort': state.sort.name,
    });
  }
}
