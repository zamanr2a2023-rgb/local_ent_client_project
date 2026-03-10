import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_transport/l10n/app_localizations.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../app/ui/components/app_button.dart';
import '../../../../app/ui/components/list_filters/filter_bar.dart';
import '../../../../app/ui/components/list_filters/filter_results_empty_state.dart';
import '../../../../app/ui/components/list_filters/filters_bottom_sheet.dart';
import '../../../../app/ui/components/scrollable_page_body.dart';
import '../../../../app/ui/components/separated_sliver_list.dart';
import '../../../../app/presentation/widgets/settings_action_button.dart';
import '../../../fleet/domain/entities/vehicle.dart';
import '../../../fleet/domain/entities/vehicle_transport_type.dart';
import '../../domain/entities/admin_user.dart';
import '../../../auth/presentation/providers/auth_status_provider.dart';
import '../providers/admin_vehicle_action_controller.dart';
import '../providers/admin_vehicle_action_state.dart';
import '../providers/admin_vehicle_list_provider.dart';
import '../providers/admin_driver_vehicle_assignment_controller.dart';
import '../providers/admin_driver_vehicle_assignment_state.dart';
import '../providers/admin_driver_vehicle_assignments_provider.dart';
import '../providers/admin_driver_users_provider.dart';
import '../providers/admin_fleet_filters_provider.dart';
import '../providers/vehicle_transport_types_provider.dart';
import '../widgets/admin_assign_driver_sheet.dart';
import '../widgets/admin_vehicle_card.dart';
import '../widgets/admin_vehicle_form_sheet.dart';

class AdminFleetScreen extends ConsumerStatefulWidget {
  const AdminFleetScreen({super.key});

  @override
  ConsumerState<AdminFleetScreen> createState() => _AdminFleetScreenState();
}

class _AdminFleetScreenState extends ConsumerState<AdminFleetScreen> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final filters = ref.watch(adminFleetFiltersProvider);
    final vehicles =
        ref.watch(adminVehicleListProvider).valueOrNull ?? const [];
    ref.listen(adminVehicleActionControllerProvider, (previous, next) {
      if (next.status == AdminVehicleActionStatus.success) {
        final message = next.action == AdminVehicleActionType.create
            ? l10n.adminFleetCreateSuccess
            : next.action == AdminVehicleActionType.delete
            ? l10n.adminFleetDeleteSuccess
            : l10n.adminFleetUpdateSuccess;
        _showSnackBar(context, message, isError: false);
        ref.read(adminVehicleActionControllerProvider.notifier).reset();
      }
      if (next.status == AdminVehicleActionStatus.error) {
        final message = next.error == AdminVehicleActionError.missingFields
            ? l10n.adminFleetMissingFieldsError
            : l10n.adminFleetRequestFailedError;
        _showSnackBar(context, message, isError: true);
      }
    });
    ref.listen(adminDriverVehicleAssignmentControllerProvider, (
      previous,
      next,
    ) {
      if (next.status == AdminDriverVehicleAssignmentStatus.success) {
        _showSnackBar(
          context,
          l10n.adminDriverVehicleAssignSuccess,
          isError: false,
        );
        ref
            .read(adminDriverVehicleAssignmentControllerProvider.notifier)
            .reset();
      }
      if (next.status == AdminDriverVehicleAssignmentStatus.error) {
        _showSnackBar(
          context,
          l10n.adminDriverVehicleAssignError,
          isError: true,
        );
      }
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l10n.adminFleetTitle),
        actions: [
          SettingsActionButton(tooltip: l10n.settingsAction),
        ],
      ),
      body: SafeArea(
        child: ScrollablePageBody(
          header: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.adminFleetHeadline,
                style: AppTypography.headline,
              ),
              const SizedBox(height: AppSpacing.s8),
              Text(
                l10n.adminFleetDescription,
                style: AppTypography.body,
              ),
              const SizedBox(height: AppSpacing.s16),
              AppPrimaryButton(
                label: l10n.adminFleetPrimaryAction,
                onPressed: () => _openCreateSheet(context),
              ),
              const SizedBox(height: AppSpacing.s16),
              _FleetTopFiltersBar(
                filters: filters,
                onSearchChanged: ref
                    .read(adminFleetFiltersProvider.notifier)
                    .updateSearchQuery,
                onStatusChipSelected: _handleStatusChipSelection,
                onSortChanged: ref
                    .read(adminFleetFiltersProvider.notifier)
                    .updateSort,
                onResetFilters: () =>
                    ref.read(adminFleetFiltersProvider.notifier).reset(),
                onOpenAdvancedFilters: () => _openAdvancedFiltersSheet(
                  context,
                  filters,
                  vehicles,
                ),
              ),
              const SizedBox(height: AppSpacing.s24),
              Text(
                l10n.adminFleetListTitle,
                style: AppTypography.title,
              ),
              const SizedBox(height: AppSpacing.s12),
            ],
          ),
          contentSlivers: _buildFleetSlivers(
            context,
            l10n,
            filters: filters,
            onResetFilters: () =>
                ref.read(adminFleetFiltersProvider.notifier).reset(),
            onAdjustFilters: () =>
                _openAdvancedFiltersSheet(context, filters, vehicles),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildFleetSlivers(
    BuildContext context,
    AppLocalizations l10n, {
    required AdminFleetFiltersState filters,
    required VoidCallback onResetFilters,
    required VoidCallback onAdjustFilters,
  }) {
    final authStatus = ref.watch(authStatusProvider).asData?.value;
    if (authStatus == null || !authStatus.isAvailable) {
      return <Widget>[
        _buildStateSliver(
          _ErrorState(
            title: l10n.authErrorTitle,
            actionLabel: l10n.authErrorRetry,
            onRetry: () => ref.invalidate(authStatusProvider),
          ),
        ),
      ];
    }
    final vehiclesAsync = ref.watch(adminVehicleListProvider);
    final vehicleAssignments = ref.watch(vehicleToDriverAssignmentMapProvider);
    final driversAsync = ref.watch(adminDriverUsersProvider);
    final driverMap = driversAsync.maybeWhen(
      data: (drivers) => {for (final driver in drivers) driver.id: driver},
      orElse: () => <String, AdminUser>{},
    );

    return vehiclesAsync.when(
      data: (vehicles) {
        final filteredVehicles = _applyFilters(
          vehicles,
          filters,
          vehicleAssignments: vehicleAssignments,
          driverMap: driverMap,
        );
        if (filteredVehicles.isEmpty) {
          return <Widget>[
            _buildStateSliver(
              filters.hasActiveFilters
                  ? FilterResultsEmptyState(
                      onResetFilters: onResetFilters,
                      onAdjustFilters: onAdjustFilters,
                    )
                  : _EmptyState(
                      title: l10n.adminFleetEmptyTitle,
                      description: l10n.adminFleetEmptyDescription,
                    ),
            ),
          ];
        }
        return <Widget>[
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s24),
            sliver: SeparatedSliverList(
              itemCount: filteredVehicles.length,
              separatorBuilder: (_, _) =>
                  const SizedBox(height: AppSpacing.s12),
              itemBuilder: (context, index) {
                final vehicle = filteredVehicles[index];
                final assignedDriverId = vehicleAssignments[vehicle.id];
                final assignedDriver = assignedDriverId == null
                    ? null
                    : driverMap[assignedDriverId];
                final assignedDriverLabel = assignedDriverId == null
                    ? l10n.adminDriverVehicleAssignedDriverEmpty
                    : l10n.adminDriverVehicleAssignedDriver(
                        assignedDriver?.name.isNotEmpty ?? false
                            ? assignedDriver!.name
                            : (assignedDriver?.email ?? assignedDriverId),
                      );
                return AdminVehicleCard(
                  vehicle: vehicle,
                  onTap: () => _openEditSheet(context, vehicle),
                  onDelete: () => _confirmDelete(context, vehicle),
                  assignedDriverLabel: assignedDriverLabel,
                  onAssignDriver: vehicle.isActive
                      ? () => _openAssignDriverSheet(
                          context,
                          vehicle,
                          assignedDriverId,
                        )
                      : null,
                );
              },
            ),
          ),
        ];
      },
      loading: () => <Widget>[
        _buildStateSliver(
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: AppSpacing.s12),
                Text(
                  l10n.adminFleetLoadingMessage,
                  style: AppTypography.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ],
      error: (error, stackTrace) {
        developer.log(
          'Falha ao carregar viaturas.',
          name: 'AdminFleetScreen',
          error: error,
          stackTrace: stackTrace,
        );
        return <Widget>[
          _buildStateSliver(
            _ErrorState(
              title: l10n.adminFleetLoadErrorTitle,
              actionLabel: l10n.adminFleetLoadErrorAction,
              onRetry: () => ref.invalidate(adminVehicleListProvider),
            ),
          ),
        ];
      },
    );
  }

  Widget _buildStateSliver(Widget child) {
    return SliverFillRemaining(
      hasScrollBody: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s24),
        child: child,
      ),
    );
  }

  List<Vehicle> _applyFilters(
    List<Vehicle> vehicles,
    AdminFleetFiltersState filters, {
    required Map<String, String> vehicleAssignments,
    required Map<String, AdminUser> driverMap,
  }) {
    final query = _normalize(filters.searchQuery);
    final filtered =
        vehicles
            .where((vehicle) {
              if (!_matchesStatus(vehicle, filters.status)) {
                return false;
              }
              if (!_matchesAssignment(
                vehicle,
                filters.assignment,
                vehicleAssignments,
              )) {
                return false;
              }
              if (!_matchesTransportType(vehicle, filters.transportTypeId)) {
                return false;
              }
              if (query.isEmpty) {
                return true;
              }
              return _matchesSearch(
                vehicle,
                query,
                vehicleAssignments,
                driverMap,
              );
            })
            .toList(growable: false)
          ..sort((left, right) => _compareVehicles(left, right, filters.sort));
    return filtered;
  }

  bool _matchesStatus(Vehicle vehicle, AdminFleetStatusFilter status) {
    switch (status) {
      case AdminFleetStatusFilter.all:
        return true;
      case AdminFleetStatusFilter.active:
        return vehicle.isActive;
      case AdminFleetStatusFilter.inactive:
        return !vehicle.isActive;
    }
  }

  bool _matchesAssignment(
    Vehicle vehicle,
    AdminFleetAssignmentFilter assignment,
    Map<String, String> vehicleAssignments,
  ) {
    if (assignment == AdminFleetAssignmentFilter.all) {
      return true;
    }
    final hasAssignedDriver =
        vehicleAssignments[vehicle.id]?.trim().isNotEmpty ?? false;
    if (assignment == AdminFleetAssignmentFilter.assigned) {
      return hasAssignedDriver;
    }
    return !hasAssignedDriver;
  }

  bool _matchesTransportType(Vehicle vehicle, String? transportTypeId) {
    if (transportTypeId == null || transportTypeId.trim().isEmpty) {
      return true;
    }
    return vehicle.defaultTransportType?.id == transportTypeId;
  }

  bool _matchesSearch(
    Vehicle vehicle,
    String query,
    Map<String, String> vehicleAssignments,
    Map<String, AdminUser> driverMap,
  ) {
    final assignedDriverId = vehicleAssignments[vehicle.id];
    final assignedDriver = assignedDriverId == null
        ? null
        : driverMap[assignedDriverId];
    final values = <String>[
      vehicle.id,
      vehicle.plate,
      vehicle.model,
      vehicle.notes,
      vehicle.defaultTransportType?.name ?? '',
      assignedDriver?.name ?? '',
      assignedDriver?.email ?? '',
      assignedDriver?.phone ?? '',
    ];
    return values.any((value) => _normalize(value).contains(query));
  }

  int _compareVehicles(
    Vehicle left,
    Vehicle right,
    AdminFleetSortOption sort,
  ) {
    switch (sort) {
      case AdminFleetSortOption.plateAscending:
        return _normalize(left.plate).compareTo(_normalize(right.plate));
      case AdminFleetSortOption.plateDescending:
        return _normalize(right.plate).compareTo(_normalize(left.plate));
      case AdminFleetSortOption.newest:
        final leftCreatedAt =
            left.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final rightCreatedAt =
            right.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        return rightCreatedAt.compareTo(leftCreatedAt);
      case AdminFleetSortOption.oldest:
        final leftCreatedAt =
            left.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final rightCreatedAt =
            right.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        return leftCreatedAt.compareTo(rightCreatedAt);
    }
  }

  String _normalize(String? value) {
    if (value == null) {
      return '';
    }
    return value.trim().toLowerCase();
  }

  void _handleStatusChipSelection(Object value) {
    final notifier = ref.read(adminFleetFiltersProvider.notifier);
    switch (value) {
      case 'active':
        notifier.updateStatus(AdminFleetStatusFilter.active);
        return;
      case 'inactive':
        notifier.updateStatus(AdminFleetStatusFilter.inactive);
        return;
      default:
        notifier.updateStatus(AdminFleetStatusFilter.all);
        return;
    }
  }

  Future<void> _openAdvancedFiltersSheet(
    BuildContext context,
    AdminFleetFiltersState filters,
    List<Vehicle> vehicles,
  ) {
    final l10n = AppLocalizations.of(context);
    var selectedAssignment = filters.assignment;
    var selectedTransportTypeId = filters.transportTypeId;
    final transportTypes = <VehicleTransportType>[
      for (final vehicle in vehicles)
        if (vehicle.defaultTransportType != null) vehicle.defaultTransportType!,
    ];
    final uniqueTransportTypes = <String, VehicleTransportType>{};
    for (final item in transportTypes) {
      uniqueTransportTypes[item.id] = item;
    }
    final orderedTransportTypes = uniqueTransportTypes.values.toList(
      growable: false,
    )..sort((left, right) => left.name.compareTo(right.name));

    return FiltersBottomSheet.show(
      context: context,
      title: l10n.listFiltersMoreAction,
      child: StatefulBuilder(
        builder: (context, setState) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DropdownButtonFormField<AdminFleetAssignmentFilter>(
                initialValue: selectedAssignment,
                decoration: InputDecoration(
                  labelText: l10n.listFiltersAssignmentLabel,
                  border: const OutlineInputBorder(),
                ),
                items: [
                  DropdownMenuItem(
                    value: AdminFleetAssignmentFilter.all,
                    child: Text(l10n.listFiltersScopeAll),
                  ),
                  DropdownMenuItem(
                    value: AdminFleetAssignmentFilter.assigned,
                    child: Text(l10n.listFiltersAssignmentAssigned),
                  ),
                  DropdownMenuItem(
                    value: AdminFleetAssignmentFilter.unassigned,
                    child: Text(l10n.listFiltersAssignmentUnassigned),
                  ),
                ],
                onChanged: (value) {
                  if (value == null) {
                    return;
                  }
                  setState(() => selectedAssignment = value);
                },
              ),
              const SizedBox(height: AppSpacing.s12),
              DropdownButtonFormField<String?>(
                initialValue: selectedTransportTypeId,
                decoration: InputDecoration(
                  labelText: l10n.adminFleetDefaultTransportLabel,
                  border: const OutlineInputBorder(),
                ),
                items: [
                  DropdownMenuItem<String?>(
                    value: null,
                    child: Text(l10n.listFiltersScopeAll),
                  ),
                  ...orderedTransportTypes.map(
                    (item) => DropdownMenuItem<String?>(
                      value: item.id,
                      child: Text(item.name),
                    ),
                  ),
                ],
                onChanged: (value) {
                  setState(() => selectedTransportTypeId = value);
                },
              ),
            ],
          );
        },
      ),
      onClear: () {
        ref.read(adminFleetFiltersProvider.notifier).reset();
        Navigator.of(context).pop();
      },
      onApply: () {
        final notifier = ref.read(adminFleetFiltersProvider.notifier);
        notifier.updateAssignment(selectedAssignment);
        notifier.updateTransportTypeId(selectedTransportTypeId);
        Navigator.of(context).pop();
      },
    );
  }

  void _openCreateSheet(BuildContext context) {
    developer.log(
      'A abrir formulário de criação de viatura.',
      name: 'AdminFleetScreen',
    );
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Consumer(
          builder: (context, ref, _) {
            final actionState = ref.watch(adminVehicleActionControllerProvider);
            final transportTypes = ref
                .watch(vehicleTransportTypesProvider)
                .maybeWhen(
                  data: (types) => types,
                  orElse: () => const <VehicleTransportType>[],
                );
            return AdminVehicleFormSheet(
              mode: AdminVehicleFormMode.create,
              isSubmitting: actionState.isLoading,
              errorMessage: _sheetErrorMessage(actionState, context),
              transportTypes: transportTypes,
              onSubmit: (payload) {
                return ref
                    .read(adminVehicleActionControllerProvider.notifier)
                    .createVehicle(
                      plate: payload.plate,
                      model: payload.model,
                      capacityText: payload.capacity,
                      isActive: payload.isActive,
                      notes: payload.notes,
                      defaultTransportType: payload.defaultTransportType,
                      photoBytes: payload.photoBytes,
                      photoContentType: payload.photoContentType,
                    );
              },
            );
          },
        );
      },
    );
  }

  void _openEditSheet(BuildContext context, Vehicle vehicle) {
    developer.log(
      'A abrir edição da viatura ${vehicle.id}.',
      name: 'AdminFleetScreen',
    );
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Consumer(
          builder: (context, ref, _) {
            final actionState = ref.watch(adminVehicleActionControllerProvider);
            final transportTypes = ref
                .watch(vehicleTransportTypesProvider)
                .maybeWhen(
                  data: (types) => types,
                  orElse: () => const <VehicleTransportType>[],
                );
            return AdminVehicleFormSheet(
              mode: AdminVehicleFormMode.edit,
              vehicle: vehicle,
              isSubmitting: actionState.isLoading,
              errorMessage: _sheetErrorMessage(actionState, context),
              transportTypes: transportTypes,
              onSubmit: (payload) {
                return ref
                    .read(adminVehicleActionControllerProvider.notifier)
                    .updateVehicle(
                      id: vehicle.id,
                      plate: payload.plate,
                      model: payload.model,
                      capacityText: payload.capacity,
                      isActive: payload.isActive,
                      notes: payload.notes,
                      defaultTransportType: payload.defaultTransportType,
                      photoBytes: payload.photoBytes,
                      photoContentType: payload.photoContentType,
                    );
              },
            );
          },
        );
      },
    );
  }

  void _openAssignDriverSheet(
    BuildContext context,
    Vehicle vehicle,
    String? assignedDriverId,
  ) {
    developer.log(
      'A abrir atribuição de motorista para ${vehicle.id}.',
      name: 'AdminFleetScreen',
    );
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Consumer(
          builder: (context, ref, _) {
            final driversAsync = ref.watch(adminDriverUsersProvider);
            final assignmentState = ref.watch(
              adminDriverVehicleAssignmentControllerProvider,
            );
            final drivers = driversAsync.maybeWhen(
              data: (items) => items,
              orElse: () => const <AdminUser>[],
            );
            return AdminAssignDriverSheet(
              vehicle: vehicle,
              drivers: drivers,
              assignedDriverId: assignedDriverId,
              isSubmitting: assignmentState.isLoading,
              onAssign: (driverId) {
                return ref
                    .read(
                      adminDriverVehicleAssignmentControllerProvider.notifier,
                    )
                    .assignVehicleToDriver(
                      driverId: driverId,
                      vehicleId: vehicle.id,
                    );
              },
            );
          },
        );
      },
    );
  }

  Future<void> _confirmDelete(BuildContext context, Vehicle vehicle) async {
    final l10n = AppLocalizations.of(context);
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(l10n.adminFleetDeleteTitle),
          content: Text(l10n.adminFleetDeleteDescription),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.adminFleetDeleteCancel),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.adminFleetDeleteConfirm),
            ),
          ],
        );
      },
    );
    if (shouldDelete != true) {
      return;
    }
    await ref
        .read(adminVehicleActionControllerProvider.notifier)
        .deleteVehicle(vehicle.id);
  }

  String? _sheetErrorMessage(
    AdminVehicleActionState actionState,
    BuildContext context,
  ) {
    if (actionState.status != AdminVehicleActionStatus.error) {
      return null;
    }
    final l10n = AppLocalizations.of(context);
    switch (actionState.error) {
      case AdminVehicleActionError.missingFields:
        return l10n.adminFleetMissingFieldsError;
      case AdminVehicleActionError.requestFailed:
        return l10n.adminFleetRequestFailedError;
      case null:
        return null;
    }
  }

  void _showSnackBar(
    BuildContext context,
    String message, {
    required bool isError,
  }) {
    final color = isError
        ? Theme.of(context).colorScheme.error
        : AppColors.brand;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
      ),
    );
  }
}

class _FleetTopFiltersBar extends StatelessWidget {
  const _FleetTopFiltersBar({
    required this.filters,
    required this.onSearchChanged,
    required this.onStatusChipSelected,
    required this.onSortChanged,
    required this.onResetFilters,
    required this.onOpenAdvancedFilters,
  });

  final AdminFleetFiltersState filters;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<Object> onStatusChipSelected;
  final ValueChanged<AdminFleetSortOption> onSortChanged;
  final VoidCallback onResetFilters;
  final VoidCallback onOpenAdvancedFilters;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return FilterBar<AdminFleetSortOption>(
      searchValue: filters.searchQuery,
      searchHint: l10n.listFiltersSearchAdminFleetHint,
      onSearchChanged: onSearchChanged,
      quickChips: <FilterBarChipOption<Object>>[
        FilterBarChipOption<Object>(
          value: 'all',
          label: l10n.listFiltersScopeAll,
          isSelected: filters.status == AdminFleetStatusFilter.all,
        ),
        FilterBarChipOption<Object>(
          value: 'active',
          label: l10n.adminFleetActiveLabel,
          isSelected: filters.status == AdminFleetStatusFilter.active,
        ),
        FilterBarChipOption<Object>(
          value: 'inactive',
          label: l10n.adminFleetInactiveLabel,
          isSelected: filters.status == AdminFleetStatusFilter.inactive,
        ),
      ],
      selectedSort: filters.sort,
      sortOptions: <FilterBarSortOption<AdminFleetSortOption>>[
        FilterBarSortOption<AdminFleetSortOption>(
          value: AdminFleetSortOption.plateAscending,
          label: l10n.listFiltersSortAlphabetical,
        ),
        FilterBarSortOption<AdminFleetSortOption>(
          value: AdminFleetSortOption.plateDescending,
          label: l10n.listFiltersSortReverseAlphabetical,
        ),
        FilterBarSortOption<AdminFleetSortOption>(
          value: AdminFleetSortOption.newest,
          label: l10n.listFiltersSortNewest,
        ),
        FilterBarSortOption<AdminFleetSortOption>(
          value: AdminFleetSortOption.oldest,
          label: l10n.listFiltersSortOldest,
        ),
      ],
      hasActiveFilters: filters.hasActiveFilters,
      onResetFilters: onResetFilters,
      onChipSelected: onStatusChipSelected,
      onSortSelected: onSortChanged,
      onMoreFiltersPressed: onOpenAdvancedFilters,
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.title,
    required this.description,
  });

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            title,
            style: AppTypography.title,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.s8),
          Text(
            description,
            style: AppTypography.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({
    required this.title,
    required this.actionLabel,
    required this.onRetry,
  });

  final String title;
  final String actionLabel;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            title,
            style: AppTypography.title,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.s16),
          AppPrimaryButton(
            label: actionLabel,
            onPressed: onRetry,
          ),
        ],
      ),
    );
  }
}
