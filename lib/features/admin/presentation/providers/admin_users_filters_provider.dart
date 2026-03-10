import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/preferences/list_filters_preferences_service.dart';
import '../../../../core/services/providers/list_filters_preferences_service_provider.dart';

enum AdminUsersRoleFilter { all, client, driver, manager, admin }

enum AdminUsersStatusFilter { all, active, inactive }

enum AdminUsersDriverAvailabilityFilter { all, available, unavailable }

enum AdminUsersSortOption { nameAscending, nameDescending, newest, oldest }

class AdminUsersFiltersState {
  const AdminUsersFiltersState({
    required this.searchQuery,
    required this.role,
    required this.status,
    required this.driverAvailability,
    required this.sort,
  });

  final String searchQuery;
  final AdminUsersRoleFilter role;
  final AdminUsersStatusFilter status;
  final AdminUsersDriverAvailabilityFilter driverAvailability;
  final AdminUsersSortOption sort;

  bool get hasActiveFilters {
    return searchQuery.trim().isNotEmpty ||
        role != AdminUsersRoleFilter.all ||
        status != AdminUsersStatusFilter.all ||
        driverAvailability != AdminUsersDriverAvailabilityFilter.all ||
        sort != AdminUsersSortOption.nameAscending;
  }

  AdminUsersFiltersState copyWith({
    String? searchQuery,
    AdminUsersRoleFilter? role,
    AdminUsersStatusFilter? status,
    AdminUsersDriverAvailabilityFilter? driverAvailability,
    AdminUsersSortOption? sort,
  }) {
    return AdminUsersFiltersState(
      searchQuery: searchQuery ?? this.searchQuery,
      role: role ?? this.role,
      status: status ?? this.status,
      driverAvailability: driverAvailability ?? this.driverAvailability,
      sort: sort ?? this.sort,
    );
  }
}

final adminUsersFiltersProvider =
    StateNotifierProvider<AdminUsersFiltersController, AdminUsersFiltersState>(
      (ref) => AdminUsersFiltersController(
        ref.watch(listFiltersPreferencesServiceProvider),
      )..initialize(),
    );

class AdminUsersFiltersController
    extends StateNotifier<AdminUsersFiltersState> {
  AdminUsersFiltersController(this._preferencesService)
    : super(
        const AdminUsersFiltersState(
          searchQuery: '',
          role: AdminUsersRoleFilter.all,
          status: AdminUsersStatusFilter.all,
          driverAvailability: AdminUsersDriverAvailabilityFilter.all,
          sort: AdminUsersSortOption.nameAscending,
        ),
      );

  static const String _prefsScope = 'adminUsers';

  final ListFiltersPreferencesService _preferencesService;

  Future<void> initialize() async {
    final persisted = await _preferencesService.read(_prefsScope);
    if (persisted == null) {
      return;
    }
    final roleName = persisted['role'] as String?;
    final statusName = persisted['status'] as String?;
    final driverAvailabilityName = persisted['driverAvailability'] as String?;
    final sortName = persisted['sort'] as String?;
    final searchQuery = persisted['searchQuery'] as String? ?? '';

    state = state.copyWith(
      searchQuery: searchQuery,
      role: AdminUsersRoleFilter.values
          .cast<AdminUsersRoleFilter?>()
          .firstWhere(
            (value) => value?.name == roleName,
            orElse: () => AdminUsersRoleFilter.all,
          ),
      status: AdminUsersStatusFilter.values
          .cast<AdminUsersStatusFilter?>()
          .firstWhere(
            (value) => value?.name == statusName,
            orElse: () => AdminUsersStatusFilter.all,
          ),
      driverAvailability: AdminUsersDriverAvailabilityFilter.values
          .cast<AdminUsersDriverAvailabilityFilter?>()
          .firstWhere(
            (value) => value?.name == driverAvailabilityName,
            orElse: () => AdminUsersDriverAvailabilityFilter.all,
          ),
      sort: AdminUsersSortOption.values
          .cast<AdminUsersSortOption?>()
          .firstWhere(
            (value) => value?.name == sortName,
            orElse: () => AdminUsersSortOption.nameAscending,
          ),
    );
  }

  void updateSearchQuery(String searchQuery) {
    state = state.copyWith(searchQuery: searchQuery);
    unawaited(_persist());
  }

  void updateRole(AdminUsersRoleFilter role) {
    developer.log(
      'A atualizar filtro de função para ${role.name}.',
      name: 'AdminUsersFiltersController',
    );
    final shouldResetAvailability =
        role != AdminUsersRoleFilter.all && role != AdminUsersRoleFilter.driver;
    state = state.copyWith(
      role: role,
      driverAvailability: shouldResetAvailability
          ? AdminUsersDriverAvailabilityFilter.all
          : null,
    );
    unawaited(_persist());
  }

  void updateStatus(AdminUsersStatusFilter status) {
    developer.log(
      'A atualizar filtro de estado para ${status.name}.',
      name: 'AdminUsersFiltersController',
    );
    state = state.copyWith(status: status);
    unawaited(_persist());
  }

  void updateDriverAvailability(AdminUsersDriverAvailabilityFilter value) {
    developer.log(
      'A atualizar filtro de disponibilidade para ${value.name}.',
      name: 'AdminUsersFiltersController',
    );
    state = state.copyWith(driverAvailability: value);
    unawaited(_persist());
  }

  void updateSort(AdminUsersSortOption sort) {
    developer.log(
      'A atualizar ordenação para ${sort.name}.',
      name: 'AdminUsersFiltersController',
    );
    state = state.copyWith(sort: sort);
    unawaited(_persist());
  }

  void reset() {
    state = const AdminUsersFiltersState(
      searchQuery: '',
      role: AdminUsersRoleFilter.all,
      status: AdminUsersStatusFilter.all,
      driverAvailability: AdminUsersDriverAvailabilityFilter.all,
      sort: AdminUsersSortOption.nameAscending,
    );
    unawaited(_preferencesService.clear(_prefsScope));
  }

  Future<void> _persist() {
    return _preferencesService.write(_prefsScope, <String, dynamic>{
      'searchQuery': state.searchQuery,
      'role': state.role.name,
      'status': state.status.name,
      'driverAvailability': state.driverAvailability.name,
      'sort': state.sort.name,
    });
  }
}
