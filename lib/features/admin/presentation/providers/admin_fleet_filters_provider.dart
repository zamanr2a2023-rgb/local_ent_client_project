import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/preferences/list_filters_preferences_service.dart';
import '../../../../core/services/providers/list_filters_preferences_service_provider.dart';

enum AdminFleetStatusFilter { all, active, inactive }

enum AdminFleetAssignmentFilter { all, assigned, unassigned }

enum AdminFleetSortOption { plateAscending, plateDescending, newest, oldest }

class AdminFleetFiltersState {
  const AdminFleetFiltersState({
    required this.searchQuery,
    required this.status,
    required this.assignment,
    required this.transportTypeId,
    required this.sort,
  });

  final String searchQuery;
  final AdminFleetStatusFilter status;
  final AdminFleetAssignmentFilter assignment;
  final String? transportTypeId;
  final AdminFleetSortOption sort;

  bool get hasActiveFilters {
    return searchQuery.trim().isNotEmpty ||
        status != AdminFleetStatusFilter.all ||
        assignment != AdminFleetAssignmentFilter.all ||
        (transportTypeId != null && transportTypeId!.trim().isNotEmpty) ||
        sort != AdminFleetSortOption.plateAscending;
  }

  AdminFleetFiltersState copyWith({
    String? searchQuery,
    AdminFleetStatusFilter? status,
    AdminFleetAssignmentFilter? assignment,
    String? transportTypeId,
    AdminFleetSortOption? sort,
    bool clearTransportType = false,
  }) {
    return AdminFleetFiltersState(
      searchQuery: searchQuery ?? this.searchQuery,
      status: status ?? this.status,
      assignment: assignment ?? this.assignment,
      transportTypeId: clearTransportType
          ? null
          : transportTypeId ?? this.transportTypeId,
      sort: sort ?? this.sort,
    );
  }
}

final adminFleetFiltersProvider =
    StateNotifierProvider<AdminFleetFiltersController, AdminFleetFiltersState>(
      (ref) => AdminFleetFiltersController(
        ref.watch(listFiltersPreferencesServiceProvider),
      )..initialize(),
    );

class AdminFleetFiltersController
    extends StateNotifier<AdminFleetFiltersState> {
  AdminFleetFiltersController(this._preferencesService)
    : super(
        const AdminFleetFiltersState(
          searchQuery: '',
          status: AdminFleetStatusFilter.all,
          assignment: AdminFleetAssignmentFilter.all,
          transportTypeId: null,
          sort: AdminFleetSortOption.plateAscending,
        ),
      );

  static const String _prefsScope = 'adminFleet';

  final ListFiltersPreferencesService _preferencesService;

  Future<void> initialize() async {
    final persisted = await _preferencesService.read(_prefsScope);
    if (persisted == null) {
      return;
    }
    final statusName = persisted['status'] as String?;
    final assignmentName = persisted['assignment'] as String?;
    final transportTypeId = persisted['transportTypeId'] as String?;
    final sortName = persisted['sort'] as String?;
    final searchQuery = persisted['searchQuery'] as String? ?? '';

    state = state.copyWith(
      searchQuery: searchQuery,
      status: AdminFleetStatusFilter.values
          .cast<AdminFleetStatusFilter?>()
          .firstWhere(
            (value) => value?.name == statusName,
            orElse: () => AdminFleetStatusFilter.all,
          ),
      assignment: AdminFleetAssignmentFilter.values
          .cast<AdminFleetAssignmentFilter?>()
          .firstWhere(
            (value) => value?.name == assignmentName,
            orElse: () => AdminFleetAssignmentFilter.all,
          ),
      transportTypeId: transportTypeId == null || transportTypeId.trim().isEmpty
          ? null
          : transportTypeId,
      sort: AdminFleetSortOption.values
          .cast<AdminFleetSortOption?>()
          .firstWhere(
            (value) => value?.name == sortName,
            orElse: () => AdminFleetSortOption.plateAscending,
          ),
    );
  }

  void updateSearchQuery(String searchQuery) {
    state = state.copyWith(searchQuery: searchQuery);
    unawaited(_persist());
  }

  void updateStatus(AdminFleetStatusFilter status) {
    developer.log(
      'A atualizar filtro de estado da frota para ${status.name}.',
      name: 'AdminFleetFiltersController',
    );
    state = state.copyWith(status: status);
    unawaited(_persist());
  }

  void updateAssignment(AdminFleetAssignmentFilter assignment) {
    developer.log(
      'A atualizar filtro de atribuição para ${assignment.name}.',
      name: 'AdminFleetFiltersController',
    );
    state = state.copyWith(assignment: assignment);
    unawaited(_persist());
  }

  void updateTransportTypeId(String? transportTypeId) {
    developer.log(
      'A atualizar filtro de tipo de transporte para $transportTypeId.',
      name: 'AdminFleetFiltersController',
    );
    state = state.copyWith(
      transportTypeId: transportTypeId,
      clearTransportType:
          transportTypeId == null || transportTypeId.trim().isEmpty,
    );
    unawaited(_persist());
  }

  void updateSort(AdminFleetSortOption sort) {
    developer.log(
      'A atualizar ordenação da frota para ${sort.name}.',
      name: 'AdminFleetFiltersController',
    );
    state = state.copyWith(sort: sort);
    unawaited(_persist());
  }

  void reset() {
    state = const AdminFleetFiltersState(
      searchQuery: '',
      status: AdminFleetStatusFilter.all,
      assignment: AdminFleetAssignmentFilter.all,
      transportTypeId: null,
      sort: AdminFleetSortOption.plateAscending,
    );
    unawaited(_preferencesService.clear(_prefsScope));
  }

  Future<void> _persist() {
    return _preferencesService.write(_prefsScope, <String, dynamic>{
      'searchQuery': state.searchQuery,
      'status': state.status.name,
      'assignment': state.assignment.name,
      'transportTypeId': state.transportTypeId,
      'sort': state.sort.name,
    });
  }
}
