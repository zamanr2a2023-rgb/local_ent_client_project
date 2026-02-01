import 'package:flutter/material.dart';
import 'package:local_transport/l10n/app_localizations.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../fleet/domain/entities/vehicle.dart';
import '../../domain/entities/admin_user.dart';

class AdminAssignDriverSheet extends StatelessWidget {
  const AdminAssignDriverSheet({
    required this.vehicle,
    required this.drivers,
    required this.assignedDriverId,
    required this.isSubmitting,
    required this.onAssign,
    super.key,
  });

  final Vehicle vehicle;
  final List<AdminUser> drivers;
  final String? assignedDriverId;
  final bool isSubmitting;
  final Future<bool> Function(String driverId) onAssign;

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
              l10n.adminDriverVehicleAssignDriverTitle,
              style: AppTypography.headline,
            ),
            const SizedBox(height: AppSpacing.s8),
            Text(
              l10n.adminDriverVehicleAssignDriverDescription,
              style: AppTypography.body,
            ),
            const SizedBox(height: AppSpacing.s8),
            Text(
              '${vehicle.plate} · ${vehicle.model}',
              style: AppTypography.title,
            ),
            const SizedBox(height: AppSpacing.s16),
            if (isSubmitting)
              const LinearProgressIndicator(color: AppColors.brand),
            if (drivers.isEmpty) ...[
              const SizedBox(height: AppSpacing.s16),
              Text(
                l10n.adminDriverVehicleSelectDriverEmpty,
                style: AppTypography.bodySmall,
              ),
            ] else
              SizedBox(
                height: maxHeight,
                child: ListView.separated(
                  itemCount: drivers.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: AppSpacing.s8),
                  itemBuilder: (context, index) {
                    final driver = drivers[index];
                    final isSelected = driver.id == assignedDriverId;
                    return _DriverOption(
                      driver: driver,
                      isSelected: isSelected,
                      isDisabled: isSubmitting,
                      onTap: () async {
                        final success = await onAssign(driver.id);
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
}

class _DriverOption extends StatelessWidget {
  const _DriverOption({
    required this.driver,
    required this.isSelected,
    required this.isDisabled,
    required this.onTap,
  });

  final AdminUser driver;
  final bool isSelected;
  final bool isDisabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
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
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _displayName(driver),
                      style: AppTypography.body,
                    ),
                    const SizedBox(height: AppSpacing.s4),
                    Text(
                      driver.email ?? '',
                      style: AppTypography.bodySmall,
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

  String _displayName(AdminUser user) {
    if (user.name.isNotEmpty) {
      return user.name;
    }
    return user.email ?? '';
  }
}
