import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_transport/l10n/app_localizations.dart';

import '../../../../app/presentation/navigation/app_navigator_key.dart';
import '../../../../app/presentation/navigation/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../app/ui/components/app_button.dart';
import '../../../../app/ui/components/list_filters/filter_bar.dart';
import '../../../../app/ui/components/list_filters/filter_results_empty_state.dart';
import '../../../../app/ui/components/list_filters/filters_bottom_sheet.dart';
import '../../../../app/presentation/widgets/settings_action_button.dart';
import '../../../../app/ui/components/scrollable_page_body.dart';
import '../../../../app/ui/components/separated_sliver_list.dart';
import '../../../auth/domain/entities/manager_permission.dart';
import '../../../auth/domain/entities/profile_role.dart';
import '../../../auth/presentation/providers/manager_permissions_controller.dart';
import '../../../fleet/domain/entities/vehicle.dart';
import '../../domain/entities/admin_user.dart';
import '../../domain/entities/admin_user_draft.dart';
import '../../domain/entities/admin_user_update.dart';
import '../formatters/admin_driver_list_identity_presenter.dart';
import '../models/admin_driver_card_presentation.dart';
import '../providers/admin_user_action_controller.dart';
import '../providers/admin_user_action_state.dart';
import '../providers/admin_driver_vehicle_assignment_controller.dart';
import '../providers/admin_driver_vehicle_assignment_state.dart';
import '../providers/admin_driver_vehicle_assignments_provider.dart';
import '../providers/manager_visible_users_provider.dart';
import '../providers/admin_vehicle_lookup_provider.dart';
import '../providers/admin_vehicle_list_provider.dart';
import '../providers/admin_users_list_provider.dart';
import '../providers/admin_users_filters_provider.dart';
import '../widgets/admin_driver_technical_details_sheet.dart';
import '../widgets/admin_user_card.dart';
import '../widgets/admin_assign_vehicle_sheet.dart';
import '../widgets/admin_user_form_sheet.dart';
import '../widgets/driver_ratings_sheet.dart';

enum AdminUsersScreenMode { fullAdmin, managerRestricted }

class AdminUsersScreen extends ConsumerStatefulWidget {
  const AdminUsersScreen({
    this.mode = AdminUsersScreenMode.fullAdmin,
    super.key,
  });

  final AdminUsersScreenMode mode;

  @override
  ConsumerState<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends ConsumerState<AdminUsersScreen> {
  static const AdminDriverListIdentityPresenter _identityPresenter =
      AdminDriverListIdentityPresenter();

  bool get _isRestrictedMode =>
      widget.mode == AdminUsersScreenMode.managerRestricted;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final filters = ref.watch(adminUsersFiltersProvider);
    ref.listen(adminUserActionControllerProvider, (previous, next) {
      if (next.status == AdminUserActionStatus.success) {
        final message = next.action == AdminUserActionType.update
            ? l10n.adminUsersUpdateSuccess
            : next.action == AdminUserActionType.delete
            ? l10n.adminUsersDeleteSuccess
            : l10n.adminUsersCreateSuccess;
        _showSnackBar(context, message, isError: false);
        ref.read(adminUserActionControllerProvider.notifier).reset();
      }
      if (next.status == AdminUserActionStatus.error) {
        final message = _errorMessage(next.error, l10n);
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
        title: Text(
          _isRestrictedMode
              ? l10n.managerHomeModuleDriversTitle
              : l10n.adminUsersTitle,
        ),
        actions: [SettingsActionButton(tooltip: l10n.settingsAction)],
      ),
      body: SafeArea(
        child: ScrollablePageBody(
          header: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _isRestrictedMode
                    ? l10n.managerHomeModuleDriversTitle
                    : l10n.adminUsersHeadline,
                style: AppTypography.headline,
              ),
              const SizedBox(height: AppSpacing.s8),
              Text(
                _isRestrictedMode
                    ? l10n.managerHomeModuleDriversDescription
                    : l10n.adminUsersDescription,
                style: AppTypography.body,
              ),
              if (!_isRestrictedMode) ...[
                const SizedBox(height: AppSpacing.s16),
                AppPrimaryButton(
                  label: l10n.adminUsersPrimaryAction,
                  onPressed: () => _openCreateSheet(context),
                ),
                const SizedBox(height: AppSpacing.s16),
              ] else
                const SizedBox(height: AppSpacing.s16),
              _UsersTopFiltersBar(
                isRestrictedMode: _isRestrictedMode,
                filters: filters,
                onSearchChanged: ref
                    .read(adminUsersFiltersProvider.notifier)
                    .updateSearchQuery,
                onQuickChipSelected: (value) => _handleQuickChipSelection(
                  value,
                  isRestrictedMode: _isRestrictedMode,
                ),
                onSortChanged: ref
                    .read(adminUsersFiltersProvider.notifier)
                    .updateSort,
                onResetFilters: () =>
                    ref.read(adminUsersFiltersProvider.notifier).reset(),
                onOpenAdvancedFilters: () =>
                    _openAdvancedFiltersSheet(context, filters),
              ),
              const SizedBox(height: AppSpacing.s24),
              Text(
                _isRestrictedMode
                    ? l10n.managerDriversListTitle
                    : l10n.adminUsersListTitle,
                style: AppTypography.title,
              ),
              const SizedBox(height: AppSpacing.s12),
            ],
          ),
          contentSlivers: _buildUsersSlivers(
            context,
            l10n,
            filters: filters,
            isRestrictedMode: _isRestrictedMode,
            onResetFilters: () =>
                ref.read(adminUsersFiltersProvider.notifier).reset(),
            onAdjustFilters: () => _openAdvancedFiltersSheet(context, filters),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildUsersSlivers(
    BuildContext context,
    AppLocalizations l10n, {
    required AdminUsersFiltersState filters,
    required bool isRestrictedMode,
    required VoidCallback onResetFilters,
    required VoidCallback onAdjustFilters,
  }) {
    final canEditDriverStatus = ref.watch(
      managerHasPermissionProvider(ManagerPermission.editDriverStatus),
    );
    final canAssignVehicle = ref.watch(
      managerHasPermissionProvider(ManagerPermission.assignVehicleToDriver),
    );
    final usersAsync = isRestrictedMode
        ? ref.watch(managerVisibleUsersProvider)
        : ref.watch(adminUsersListProvider);
    final assignments = ref.watch(driverToVehicleAssignmentMapProvider);
    final vehicleLookup = ref.watch(adminVehicleLookupProvider);

    return usersAsync.when(
      data: (users) {
        final filteredUsers = _applyFilters(
          users,
          filters,
          assignments: assignments,
          vehicleLookup: vehicleLookup,
          isRestrictedMode: isRestrictedMode,
        );
        final driversWithoutVehicle = filteredUsers.where((user) {
          if (user.role != ProfileRole.driver) {
            return false;
          }
          final assignedVehicleId = assignments[user.id]?.trim();
          return assignedVehicleId == null || assignedVehicleId.isEmpty;
        }).length;
        if (driversWithoutVehicle > 0) {
          developer.log(
            'CRITICAL: listagem atual contém $driversWithoutVehicle motoristas sem viatura atribuída.',
            name: 'AdminUsersScreen',
            level: 1000,
          );
        }
        if (filteredUsers.isEmpty) {
          return <Widget>[
            _buildStateSliver(
              filters.hasActiveFilters
                  ? FilterResultsEmptyState(
                      onResetFilters: onResetFilters,
                      onAdjustFilters: onAdjustFilters,
                    )
                  : _EmptyState(
                      title: isRestrictedMode
                          ? l10n.managerDriversEmptyTitle
                          : l10n.adminUsersEmptyTitle,
                      description: isRestrictedMode
                          ? l10n.managerDriversEmptyDescription
                          : l10n.adminUsersEmptyDescription,
                    ),
            ),
          ];
        }
        return <Widget>[
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s24),
            sliver: SeparatedSliverList(
              itemCount: filteredUsers.length,
              separatorBuilder: (_, _) =>
                  const SizedBox(height: AppSpacing.s12),
              itemBuilder: (context, index) {
                final user = filteredUsers[index];
                final assignedVehicleId = assignments[user.id];
                final assignedVehicle = assignedVehicleId == null
                    ? null
                    : vehicleLookup[assignedVehicleId];
                final cardPresentation = _identityPresenter.present(
                  user: user,
                  assignedVehicleId: assignedVehicleId,
                  assignedVehicle: assignedVehicle,
                  referenceLabel: l10n.identityReferenceLabel,
                  unassignedVehicleLabel:
                      l10n.adminDriverVehicleAssignedVehicleEmpty,
                  logContext: 'AdminUsersScreen',
                );
                return AdminUserCard(
                  presentation: cardPresentation,
                  onTap: () {
                    if (isRestrictedMode) {
                      final canEditThisUser =
                          canEditDriverStatus &&
                          user.role == ProfileRole.driver;
                      if (!canEditThisUser) {
                        _showSnackBar(
                          context,
                          l10n.managerNoPermissionDescription,
                          isError: true,
                        );
                        return;
                      }
                    }
                    _openEditSheet(context, user);
                  },
                  onAssignVehicle:
                      user.role == ProfileRole.driver &&
                          (!isRestrictedMode || canAssignVehicle)
                      ? () => _openAssignVehicleSheet(
                          context,
                          user,
                          assignedVehicleId,
                        )
                      : null,
                  onViewRatings: user.role == ProfileRole.driver
                      ? () => _openDriverRatingsSheet(context, user)
                      : null,
                  onDelete: isRestrictedMode
                      ? null
                      : () => _confirmDelete(context, user),
                  onViewTechnicalDetails: () => _openTechnicalDetails(
                    context,
                    cardPresentation,
                  ),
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
                  l10n.adminUsersLoadingMessage,
                  style: AppTypography.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ],
      error: (error, stackTrace) {
        developer.log(
          'Falha ao carregar utilizadores.',
          name: 'AdminUsersScreen',
          error: error,
          stackTrace: stackTrace,
        );
        return <Widget>[
          _buildStateSliver(
            _ErrorState(
              title: l10n.adminUsersLoadErrorTitle,
              actionLabel: l10n.adminUsersLoadErrorAction,
              onRetry: () => ref.invalidate(
                isRestrictedMode
                    ? managerVisibleUsersProvider
                    : adminUsersListProvider,
              ),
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

  List<AdminUser> _applyFilters(
    List<AdminUser> users,
    AdminUsersFiltersState filters, {
    required Map<String, String> assignments,
    required Map<String, Vehicle> vehicleLookup,
    required bool isRestrictedMode,
  }) {
    final query = _normalize(filters.searchQuery);
    final filtered =
        users
            .where((user) {
              if (isRestrictedMode && user.role != ProfileRole.driver) {
                developer.log(
                  'Utilizador ${user.id} excluído da lista de motoristas por ter função ${user.role.name}.',
                  name: 'AdminUsersScreen',
                );
                return false;
              }
              if (!isRestrictedMode && !_matchesRole(user, filters.role)) {
                return false;
              }
              if (!_matchesStatus(user, filters.status)) {
                return false;
              }
              final shouldApplyDriverAvailability =
                  user.role == ProfileRole.driver &&
                  (isRestrictedMode ||
                      filters.role == AdminUsersRoleFilter.all ||
                      filters.role == AdminUsersRoleFilter.driver);
              if (shouldApplyDriverAvailability &&
                  !_matchesDriverAvailability(
                    user,
                    filters.driverAvailability,
                  )) {
                return false;
              }
              if (query.isEmpty) {
                return true;
              }
              final assignedVehicleId = assignments[user.id];
              return _matchesSearch(
                user,
                query,
                assignedVehicleId: assignedVehicleId,
                assignedVehicle: assignedVehicleId == null
                    ? null
                    : vehicleLookup[assignedVehicleId],
              );
            })
            .toList(growable: false)
          ..sort((left, right) => _compareUsers(left, right, filters.sort));
    return filtered;
  }

  bool _matchesRole(AdminUser user, AdminUsersRoleFilter role) {
    switch (role) {
      case AdminUsersRoleFilter.all:
        return true;
      case AdminUsersRoleFilter.client:
        return user.role == ProfileRole.client;
      case AdminUsersRoleFilter.driver:
        return user.role == ProfileRole.driver;
      case AdminUsersRoleFilter.manager:
        return user.role == ProfileRole.manager;
      case AdminUsersRoleFilter.admin:
        return user.role == ProfileRole.admin;
    }
  }

  bool _matchesStatus(AdminUser user, AdminUsersStatusFilter status) {
    switch (status) {
      case AdminUsersStatusFilter.all:
        return true;
      case AdminUsersStatusFilter.active:
        return user.isActive;
      case AdminUsersStatusFilter.inactive:
        return !user.isActive;
    }
  }

  bool _matchesDriverAvailability(
    AdminUser user,
    AdminUsersDriverAvailabilityFilter availability,
  ) {
    if (availability == AdminUsersDriverAvailabilityFilter.all) {
      return true;
    }
    if (user.role != ProfileRole.driver) {
      return false;
    }
    final isAvailable = user.driverAvailability ?? false;
    if (availability == AdminUsersDriverAvailabilityFilter.available) {
      return isAvailable;
    }
    return !isAvailable;
  }

  bool _matchesSearch(
    AdminUser user,
    String query, {
    required String? assignedVehicleId,
    required Vehicle? assignedVehicle,
  }) {
    final values = <String>[
      user.id,
      user.name,
      user.phone,
      user.email ?? '',
      assignedVehicleId ?? '',
      assignedVehicle?.plate ?? '',
      assignedVehicle?.model ?? '',
    ];
    return values.any((value) => _normalize(value).contains(query));
  }

  int _compareUsers(
    AdminUser left,
    AdminUser right,
    AdminUsersSortOption sort,
  ) {
    switch (sort) {
      case AdminUsersSortOption.nameAscending:
        return _displayName(left).compareTo(_displayName(right));
      case AdminUsersSortOption.nameDescending:
        return _displayName(right).compareTo(_displayName(left));
      case AdminUsersSortOption.newest:
        final leftCreatedAt =
            left.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final rightCreatedAt =
            right.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        return rightCreatedAt.compareTo(leftCreatedAt);
      case AdminUsersSortOption.oldest:
        final leftCreatedAt =
            left.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final rightCreatedAt =
            right.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        return leftCreatedAt.compareTo(rightCreatedAt);
    }
  }

  String _displayName(AdminUser user) {
    final fallback = user.email ?? user.id;
    final source = user.name.trim().isEmpty ? fallback : user.name;
    return source.trim().toLowerCase();
  }

  String _normalize(String? value) {
    if (value == null) {
      return '';
    }
    return value.trim().toLowerCase();
  }

  void _handleQuickChipSelection(
    Object value, {
    required bool isRestrictedMode,
  }) {
    final filtersNotifier = ref.read(adminUsersFiltersProvider.notifier);
    if (isRestrictedMode) {
      switch (value) {
        case 'available':
          filtersNotifier.updateDriverAvailability(
            AdminUsersDriverAvailabilityFilter.available,
          );
          return;
        case 'unavailable':
          filtersNotifier.updateDriverAvailability(
            AdminUsersDriverAvailabilityFilter.unavailable,
          );
          return;
        default:
          filtersNotifier.updateDriverAvailability(
            AdminUsersDriverAvailabilityFilter.all,
          );
          return;
      }
    }
    switch (value) {
      case 'client':
        filtersNotifier.updateRole(AdminUsersRoleFilter.client);
        return;
      case 'driver':
        filtersNotifier.updateRole(AdminUsersRoleFilter.driver);
        return;
      case 'manager':
        filtersNotifier.updateRole(AdminUsersRoleFilter.manager);
        return;
      case 'admin':
        filtersNotifier.updateRole(AdminUsersRoleFilter.admin);
        return;
      default:
        filtersNotifier.updateRole(AdminUsersRoleFilter.all);
        return;
    }
  }

  Future<void> _openAdvancedFiltersSheet(
    BuildContext context,
    AdminUsersFiltersState filters,
  ) {
    final l10n = AppLocalizations.of(context);
    var selectedStatus = filters.status;
    var selectedAvailability = filters.driverAvailability;
    return FiltersBottomSheet.show(
      context: context,
      title: l10n.listFiltersMoreAction,
      child: StatefulBuilder(
        builder: (context, setState) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DropdownButtonFormField<AdminUsersStatusFilter>(
                initialValue: selectedStatus,
                decoration: InputDecoration(
                  labelText: l10n.listFiltersStatusLabel,
                  border: const OutlineInputBorder(),
                ),
                items: [
                  DropdownMenuItem(
                    value: AdminUsersStatusFilter.all,
                    child: Text(l10n.listFiltersScopeAll),
                  ),
                  DropdownMenuItem(
                    value: AdminUsersStatusFilter.active,
                    child: Text(l10n.adminUsersActiveLabel),
                  ),
                  DropdownMenuItem(
                    value: AdminUsersStatusFilter.inactive,
                    child: Text(l10n.adminUsersInactiveLabel),
                  ),
                ],
                onChanged: (value) {
                  if (value == null) {
                    return;
                  }
                  setState(() => selectedStatus = value);
                },
              ),
              const SizedBox(height: AppSpacing.s12),
              DropdownButtonFormField<AdminUsersDriverAvailabilityFilter>(
                initialValue: selectedAvailability,
                decoration: InputDecoration(
                  labelText: l10n.adminUsersDriverAvailabilityToggle,
                  border: const OutlineInputBorder(),
                ),
                items: [
                  DropdownMenuItem(
                    value: AdminUsersDriverAvailabilityFilter.all,
                    child: Text(l10n.listFiltersScopeAll),
                  ),
                  DropdownMenuItem(
                    value: AdminUsersDriverAvailabilityFilter.available,
                    child: Text(l10n.adminUsersDriverAvailableLabel),
                  ),
                  DropdownMenuItem(
                    value: AdminUsersDriverAvailabilityFilter.unavailable,
                    child: Text(l10n.adminUsersDriverUnavailableLabel),
                  ),
                ],
                onChanged: (value) {
                  if (value == null) {
                    return;
                  }
                  setState(() => selectedAvailability = value);
                },
              ),
            ],
          );
        },
      ),
      onClear: () {
        ref.read(adminUsersFiltersProvider.notifier).reset();
        Navigator.of(context).pop();
      },
      onApply: () {
        final notifier = ref.read(adminUsersFiltersProvider.notifier);
        notifier.updateStatus(selectedStatus);
        notifier.updateDriverAvailability(selectedAvailability);
        Navigator.of(context).pop();
      },
    );
  }

  void _openCreateSheet(BuildContext context) {
    if (_isRestrictedMode) {
      return;
    }
    developer.log(
      'A abrir formulário de criação de utilizador.',
      name: 'AdminUsersScreen',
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
            final actionState = ref.watch(adminUserActionControllerProvider);
            return AdminUserFormSheet(
              mode: AdminUserFormMode.create,
              isSubmitting: actionState.isLoading,
              errorMessage: _sheetErrorMessage(actionState, context),
              onSubmit: (payload) {
                final role = payload.role;
                final availability = role == ProfileRole.driver
                    ? payload.driverAvailability
                    : false;
                return ref
                    .read(adminUserActionControllerProvider.notifier)
                    .createUser(
                      AdminUserDraft(
                        name: payload.name,
                        email: payload.email,
                        password: payload.password,
                        phone: payload.phone,
                        role: role,
                        isActive: payload.isActive,
                        driverAvailability: availability,
                      ),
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

  void _openDriverRatingsSheet(BuildContext context, AdminUser user) {
    developer.log(
      'A abrir avaliações do motorista ${user.id}.',
      name: 'AdminUsersScreen',
      level: 1000,
    );
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => SafeArea(
        top: false,
        child: DriverRatingsSheet(
          driverId: user.id,
          driverName: user.name.isEmpty ? (user.email ?? user.id) : user.name,
          driverPhotoUrl: user.photoUrl,
          onRatingTap: (tripId) {
            Navigator.of(sheetContext).pop();
            _openTripDetailFromRating(context, tripId);
          },
        ),
      ),
    );
  }

  void _openTripDetailFromRating(BuildContext context, String tripId) {
    final normalizedTripId = tripId.trim();
    if (normalizedTripId.isEmpty) {
      developer.log(
        'CRITICAL: avaliação de motorista sem tripId navegável.',
        name: 'AdminUsersScreen',
        level: 1000,
      );
      _showSnackBar(
        context,
        AppLocalizations.of(context).adminDriverRatingsTripDetailUnavailable,
        isError: true,
      );
      return;
    }
    final navigator = AppNavigatorKey.root.currentState;
    if (navigator == null) {
      developer.log(
        'CRITICAL: root navigator indisponível para abrir detalhe da viagem $normalizedTripId.',
        name: 'AdminUsersScreen',
        level: 1000,
      );
      _showSnackBar(
        context,
        AppLocalizations.of(context).adminDriverRatingsTripDetailUnavailable,
        isError: true,
      );
      return;
    }
    developer.log(
      'A abrir detalhe operacional da viagem $normalizedTripId a partir de avaliação de motorista.',
      name: 'AdminUsersScreen',
      level: 1000,
    );
    navigator.pushNamed(AppRoutes.managerTripDetail(normalizedTripId));
  }

  void _openEditSheet(BuildContext context, AdminUser user) {
    developer.log(
      'A abrir edição do utilizador ${user.id}.',
      name: 'AdminUsersScreen',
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
            final actionState = ref.watch(adminUserActionControllerProvider);
            return AdminUserFormSheet(
              mode: AdminUserFormMode.edit,
              user: user,
              roleLocked: _isRestrictedMode,
              roleOptions: _isRestrictedMode
                  ? const [ProfileRole.driver]
                  : null,
              isSubmitting: actionState.isLoading,
              errorMessage: _sheetErrorMessage(actionState, context),
              onSubmit: (payload) {
                final role = _isRestrictedMode ? user.role : payload.role;
                final availability = role == ProfileRole.driver
                    ? payload.driverAvailability
                    : false;
                return ref
                    .read(adminUserActionControllerProvider.notifier)
                    .updateUser(
                      AdminUserUpdate(
                        id: user.id,
                        name: payload.name,
                        phone: payload.phone,
                        newPassword: payload.password.trim().isEmpty
                            ? null
                            : payload.password.trim(),
                        email: payload.email.isEmpty ? null : payload.email,
                        role: role,
                        isActive: payload.isActive,
                        driverAvailability: availability,
                      ),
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

  Future<void> _confirmDelete(BuildContext context, AdminUser user) async {
    if (_isRestrictedMode) {
      return;
    }
    final l10n = AppLocalizations.of(context);
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(l10n.adminUsersDeleteTitle),
          content: Text(l10n.adminUsersDeleteDescription),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.adminUsersDeleteCancel),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.adminUsersDeleteConfirm),
            ),
          ],
        );
      },
    );
    if (shouldDelete != true) {
      return;
    }
    await ref
        .read(adminUserActionControllerProvider.notifier)
        .deleteUser(user.id);
  }

  void _openAssignVehicleSheet(
    BuildContext context,
    AdminUser driver,
    String? assignedVehicleId,
  ) {
    developer.log(
      'A abrir atribuição de viatura para ${driver.id}.',
      name: 'AdminUsersScreen',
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
            final vehiclesAsync = ref.watch(adminVehicleListProvider);
            final assignmentState = ref.watch(
              adminDriverVehicleAssignmentControllerProvider,
            );
            final vehicles = vehiclesAsync.maybeWhen(
              data: (items) =>
                  items.where((vehicle) => vehicle.isActive).toList(),
              orElse: () => const <Vehicle>[],
            );
            return AdminAssignVehicleSheet(
              driver: driver,
              vehicles: vehicles,
              assignedVehicleId: assignedVehicleId,
              isSubmitting: assignmentState.isLoading,
              onAssign: (vehicleId) {
                return ref
                    .read(
                      adminDriverVehicleAssignmentControllerProvider.notifier,
                    )
                    .assignVehicleToDriver(
                      driverId: driver.id,
                      vehicleId: vehicleId,
                    );
              },
            );
          },
        );
      },
    );
  }

  void _openTechnicalDetails(
    BuildContext context,
    AdminDriverCardPresentation presentation,
  ) {
    developer.log(
      'A abrir detalhes técnicos do motorista ${presentation.userId}.',
      name: 'AdminUsersScreen',
    );
    AdminDriverTechnicalDetailsSheet.show(
      context,
      presentation: presentation,
    );
  }

  String? _sheetErrorMessage(
    AdminUserActionState actionState,
    BuildContext context,
  ) {
    if (actionState.status != AdminUserActionStatus.error) {
      return null;
    }
    final l10n = AppLocalizations.of(context);
    return _errorMessage(actionState.error, l10n);
  }

  String _errorMessage(AdminUserActionError? error, AppLocalizations l10n) {
    switch (error) {
      case AdminUserActionError.missingFields:
        return l10n.adminUsersMissingFieldsError;
      case AdminUserActionError.emailInUse:
        return l10n.adminUsersEmailInUseError;
      case AdminUserActionError.weakPassword:
        return l10n.adminUsersWeakPasswordError;
      case AdminUserActionError.invalidEmail:
        return l10n.adminUsersInvalidEmailError;
      case AdminUserActionError.operationNotAllowed:
        return l10n.adminUsersOperationNotAllowedError;
      case AdminUserActionError.requestFailed:
        return l10n.adminUsersRequestFailedError;
      case null:
        return l10n.adminUsersRequestFailedError;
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
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message), backgroundColor: color));
  }
}

class _UsersTopFiltersBar extends StatelessWidget {
  const _UsersTopFiltersBar({
    required this.isRestrictedMode,
    required this.filters,
    required this.onSearchChanged,
    required this.onQuickChipSelected,
    required this.onSortChanged,
    required this.onResetFilters,
    required this.onOpenAdvancedFilters,
  });

  final bool isRestrictedMode;
  final AdminUsersFiltersState filters;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<Object> onQuickChipSelected;
  final ValueChanged<AdminUsersSortOption> onSortChanged;
  final VoidCallback onResetFilters;
  final VoidCallback onOpenAdvancedFilters;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return FilterBar<AdminUsersSortOption>(
      searchValue: filters.searchQuery,
      searchHint: l10n.listFiltersSearchAdminUsersHint,
      onSearchChanged: onSearchChanged,
      quickChips: isRestrictedMode
          ? <FilterBarChipOption<Object>>[
              FilterBarChipOption<Object>(
                value: 'all',
                label: l10n.listFiltersScopeAll,
                isSelected:
                    filters.driverAvailability ==
                    AdminUsersDriverAvailabilityFilter.all,
              ),
              FilterBarChipOption<Object>(
                value: 'available',
                label: l10n.adminUsersDriverAvailableLabel,
                isSelected:
                    filters.driverAvailability ==
                    AdminUsersDriverAvailabilityFilter.available,
              ),
              FilterBarChipOption<Object>(
                value: 'unavailable',
                label: l10n.adminUsersDriverUnavailableLabel,
                isSelected:
                    filters.driverAvailability ==
                    AdminUsersDriverAvailabilityFilter.unavailable,
              ),
            ]
          : <FilterBarChipOption<Object>>[
              FilterBarChipOption<Object>(
                value: 'all',
                label: l10n.listFiltersScopeAll,
                isSelected: filters.role == AdminUsersRoleFilter.all,
              ),
              FilterBarChipOption<Object>(
                value: 'client',
                label: l10n.adminUsersRoleClient,
                isSelected: filters.role == AdminUsersRoleFilter.client,
              ),
              FilterBarChipOption<Object>(
                value: 'driver',
                label: l10n.adminUsersRoleDriver,
                isSelected: filters.role == AdminUsersRoleFilter.driver,
              ),
              FilterBarChipOption<Object>(
                value: 'manager',
                label: l10n.adminUsersRoleManager,
                isSelected: filters.role == AdminUsersRoleFilter.manager,
              ),
              FilterBarChipOption<Object>(
                value: 'admin',
                label: l10n.adminUsersRoleAdmin,
                isSelected: filters.role == AdminUsersRoleFilter.admin,
              ),
            ],
      selectedSort: filters.sort,
      sortOptions: <FilterBarSortOption<AdminUsersSortOption>>[
        FilterBarSortOption<AdminUsersSortOption>(
          value: AdminUsersSortOption.nameAscending,
          label: l10n.listFiltersSortAlphabetical,
        ),
        FilterBarSortOption<AdminUsersSortOption>(
          value: AdminUsersSortOption.nameDescending,
          label: l10n.listFiltersSortReverseAlphabetical,
        ),
        FilterBarSortOption<AdminUsersSortOption>(
          value: AdminUsersSortOption.newest,
          label: l10n.listFiltersSortNewest,
        ),
        FilterBarSortOption<AdminUsersSortOption>(
          value: AdminUsersSortOption.oldest,
          label: l10n.listFiltersSortOldest,
        ),
      ],
      hasActiveFilters: filters.hasActiveFilters,
      onResetFilters: onResetFilters,
      onChipSelected: onQuickChipSelected,
      onSortSelected: onSortChanged,
      onMoreFiltersPressed: onOpenAdvancedFilters,
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.title, required this.description});

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.s8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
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
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.s8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style: AppTypography.title,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.s16),
            AppPrimaryButton(label: actionLabel, onPressed: onRetry),
          ],
        ),
      ),
    );
  }
}
