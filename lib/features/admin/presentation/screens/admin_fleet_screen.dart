import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_transport/l10n/app_localizations.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../app/ui/components/app_button.dart';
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
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s24),
          child: Column(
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
              const SizedBox(height: AppSpacing.s24),
              Text(
                l10n.adminFleetListTitle,
                style: AppTypography.title,
              ),
              const SizedBox(height: AppSpacing.s12),
              Expanded(child: _buildFleetList(context, l10n)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFleetList(BuildContext context, AppLocalizations l10n) {
    final authStatus = ref.watch(authStatusProvider).asData?.value;
    if (authStatus == null || !authStatus.isAvailable) {
      return _ErrorState(
        title: l10n.authErrorTitle,
        actionLabel: l10n.authErrorRetry,
        onRetry: () => ref.invalidate(authStatusProvider),
      );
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
        if (vehicles.isEmpty) {
          return _EmptyState(
            title: l10n.adminFleetEmptyTitle,
            description: l10n.adminFleetEmptyDescription,
          );
        }
        return ListView.separated(
          itemCount: vehicles.length,
          separatorBuilder: (context, index) =>
              const SizedBox(height: AppSpacing.s12),
          itemBuilder: (context, index) {
            final vehicle = vehicles[index];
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
        );
      },
      loading: () => Center(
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
      error: (error, stackTrace) {
        developer.log(
          'Falha ao carregar viaturas.',
          name: 'AdminFleetScreen',
          error: error,
          stackTrace: stackTrace,
        );
        return _ErrorState(
          title: l10n.adminFleetLoadErrorTitle,
          actionLabel: l10n.adminFleetLoadErrorAction,
          onRetry: () => ref.invalidate(adminVehicleListProvider),
        );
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
