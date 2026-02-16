import 'package:flutter/material.dart';
import 'package:local_transport/l10n/app_localizations.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../fleet/domain/entities/vehicle.dart';

class AdminVehicleCard extends StatelessWidget {
  const AdminVehicleCard({
    required this.vehicle,
    required this.onTap,
    required this.onDelete,
    this.onAssignDriver,
    this.assignedDriverLabel,
    super.key,
  });

  final Vehicle vehicle;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final VoidCallback? onAssignDriver;
  final String? assignedDriverLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final statusLabel = vehicle.isActive
        ? l10n.adminFleetActiveLabel
        : l10n.adminFleetInactiveLabel;
    final transportLabel =
        vehicle.defaultTransportType?.name ??
        l10n.adminFleetDefaultTransportPlaceholder;
    final photoProvider = vehicle.photoUrl == null
        ? null
        : NetworkImage(vehicle.photoUrl!);
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.s12),
        side: const BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSpacing.s12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _VehiclePhoto(photoProvider: photoProvider),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      vehicle.plate,
                      style: AppTypography.title,
                    ),
                    const SizedBox(height: AppSpacing.s4),
                    Text(
                      vehicle.model,
                      style: AppTypography.bodySmall,
                    ),
                    const SizedBox(height: AppSpacing.s8),
                    Wrap(
                      spacing: AppSpacing.s8,
                      runSpacing: AppSpacing.s4,
                      children: [
                        _Pill(label: statusLabel),
                        _Pill(
                          label:
                              '${l10n.adminFleetCapacityLabel}: ${vehicle.capacity}',
                        ),
                        _Pill(
                          label:
                              '${l10n.adminFleetDefaultTransportLabel}: $transportLabel',
                        ),
                        if (assignedDriverLabel != null)
                          _Pill(label: assignedDriverLabel!),
                      ],
                    ),
                    if (vehicle.notes.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.s8),
                      Text(
                        vehicle.notes,
                        style: AppTypography.bodySmall,
                      ),
                    ],
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline),
                color: Theme.of(context).colorScheme.error,
                tooltip: l10n.adminFleetDeleteAction,
                onPressed: onDelete,
              ),
              if (onAssignDriver != null)
                IconButton(
                  icon: const Icon(Icons.person_outline),
                  color: AppColors.icon,
                  tooltip: l10n.adminDriverVehicleAssignDriverAction,
                  onPressed: onAssignDriver,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s8,
        vertical: AppSpacing.s4,
      ),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppSpacing.s12),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(
        label,
        style: AppTypography.bodySmall,
      ),
    );
  }
}

class _VehiclePhoto extends StatelessWidget {
  const _VehiclePhoto({required this.photoProvider});

  final ImageProvider? photoProvider;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppSpacing.s72,
      height: AppSpacing.s72,
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppSpacing.s12),
        border: Border.all(color: AppColors.border),
      ),
      child: photoProvider == null
          ? const Icon(
              Icons.directions_car_outlined,
              color: AppColors.icon,
            )
          : ClipRRect(
              borderRadius: BorderRadius.circular(AppSpacing.s12),
              child: Image(
                image: photoProvider!,
                fit: BoxFit.cover,
              ),
            ),
    );
  }
}
