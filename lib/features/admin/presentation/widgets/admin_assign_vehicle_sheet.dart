import 'package:flutter/material.dart';
import 'package:local_transport/l10n/app_localizations.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../fleet/domain/entities/vehicle.dart';
import '../../domain/entities/admin_user.dart';

class AdminAssignVehicleSheet extends StatelessWidget {
  const AdminAssignVehicleSheet({
    required this.driver,
    required this.vehicles,
    required this.assignedVehicleId,
    required this.isSubmitting,
    required this.onAssign,
    super.key,
  });

  final AdminUser driver;
  final List<Vehicle> vehicles;
  final String? assignedVehicleId;
  final bool isSubmitting;
  final Future<bool> Function(String vehicleId) onAssign;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final maxHeight = MediaQuery.of(context).size.height * 0.6;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.adminDriverVehicleAssignTitle,
              style: AppTypography.headline,
            ),
            const SizedBox(height: AppSpacing.s8),
            Text(
              l10n.adminDriverVehicleAssignDescription,
              style: AppTypography.body,
            ),
            const SizedBox(height: AppSpacing.s8),
            Text(
              _displayName(driver),
              style: AppTypography.title,
            ),
            const SizedBox(height: AppSpacing.s16),
            if (isSubmitting)
              const LinearProgressIndicator(color: AppColors.brand),
            if (vehicles.isEmpty) ...[
              const SizedBox(height: AppSpacing.s16),
              Text(
                l10n.adminDriverVehicleSelectVehicleEmpty,
                style: AppTypography.bodySmall,
              ),
            ] else
              SizedBox(
                height: maxHeight,
                child: ListView.separated(
                  itemCount: vehicles.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: AppSpacing.s8),
                  itemBuilder: (context, index) {
                    final vehicle = vehicles[index];
                    final isSelected = vehicle.id == assignedVehicleId;
                    return _VehicleOption(
                      vehicle: vehicle,
                      isSelected: isSelected,
                      isDisabled: isSubmitting,
                      onTap: () async {
                        final success = await onAssign(vehicle.id);
                        if (success && context.mounted) {
                          Navigator.of(context).pop();
                        }
                      },
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _displayName(AdminUser user) {
    if (user.name.isNotEmpty) {
      return user.name;
    }
    return user.email ?? '';
  }
}

class _VehicleOption extends StatelessWidget {
  const _VehicleOption({
    required this.vehicle,
    required this.isSelected,
    required this.isDisabled,
    required this.onTap,
  });

  final Vehicle vehicle;
  final bool isSelected;
  final bool isDisabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final statusLabel = vehicle.isActive
        ? l10n.adminFleetActiveLabel
        : l10n.adminFleetInactiveLabel;
    final statusColor = vehicle.isActive ? AppColors.success : AppColors.error;
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.s12),
        side: BorderSide(
          color: isSelected ? AppColors.brand : AppColors.border,
        ),
      ),
      child: InkWell(
        onTap: isDisabled ? null : onTap,
        borderRadius: BorderRadius.circular(AppSpacing.s12),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _VehicleThumbnail(vehicle: vehicle),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      vehicle.plate,
                      style: AppTypography.body,
                    ),
                    const SizedBox(height: AppSpacing.s4),
                    Text(
                      vehicle.model,
                      style: AppTypography.bodySmall,
                    ),
                    const SizedBox(height: AppSpacing.s8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.s8,
                        vertical: AppSpacing.s4,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(AppSpacing.s8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Icon(
                            vehicle.isActive
                                ? Icons.check_circle_outline
                                : Icons.block_outlined,
                            size: 14,
                            color: statusColor,
                          ),
                          const SizedBox(width: AppSpacing.s4),
                          Text(
                            statusLabel,
                            style: AppTypography.caption.copyWith(
                              color: statusColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (isSelected)
                const Icon(
                  Icons.check_circle,
                  color: AppColors.brand,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _VehicleThumbnail extends StatelessWidget {
  const _VehicleThumbnail({required this.vehicle});

  final Vehicle vehicle;

  @override
  Widget build(BuildContext context) {
    final hasPhoto = vehicle.photoUrl?.trim().isNotEmpty ?? false;
    if (hasPhoto) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(AppSpacing.s8),
        child: Image.network(
          vehicle.photoUrl!.trim(),
          width: AppSpacing.s48,
          height: AppSpacing.s48,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => _fallback(),
        ),
      );
    }
    return _fallback();
  }

  Widget _fallback() {
    return Container(
      width: AppSpacing.s48,
      height: AppSpacing.s48,
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppSpacing.s8),
        border: Border.all(color: AppColors.border),
      ),
      child: const Icon(
        Icons.directions_car_outlined,
        color: AppColors.icon,
      ),
    );
  }
}
