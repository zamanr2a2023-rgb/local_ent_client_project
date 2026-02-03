import 'package:flutter/material.dart';
import 'package:local_transport/l10n/app_localizations.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../auth/domain/entities/profile_role.dart';
import '../../domain/entities/admin_user.dart';

class AdminUserCard extends StatelessWidget {
  const AdminUserCard({
    required this.user,
    required this.onTap,
    this.onAssignVehicle,
    this.assignedVehicleId,
    this.onDelete,
    this.onViewRatings,
    super.key,
  });

  final AdminUser user;
  final VoidCallback onTap;
  final VoidCallback? onAssignVehicle;
  final String? assignedVehicleId;
  final VoidCallback? onDelete;
  final VoidCallback? onViewRatings;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final statusColor = user.isActive
        ? AppColors.brand
        : Theme.of(context).colorScheme.error;
    final photoProvider =
        user.photoUrl == null ? null : NetworkImage(user.photoUrl!);

    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.s12),
        side: const BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.s12),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s16),
          child: Row(
            children: [
              _UserAvatar(photoProvider: photoProvider),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _displayName(user),
                      style: AppTypography.title,
                    ),
                    const SizedBox(height: AppSpacing.s4),
                    Wrap(
                      spacing: AppSpacing.s8,
                      runSpacing: AppSpacing.s4,
                      children: [
                        _StatusChip(
                          label: _roleLabel(l10n, user.role),
                          color: AppColors.background,
                          textColor: AppColors.textSecondary,
                        ),
                        _StatusChip(
                          label: user.isActive
                              ? l10n.adminUsersActiveLabel
                              : l10n.adminUsersInactiveLabel,
                          color: statusColor.withValues(alpha: 0.12),
                          textColor: statusColor,
                        ),
                        if (user.role == ProfileRole.driver)
                          _StatusChip(
                            label: (user.driverAvailability ?? false)
                                ? l10n.adminUsersDriverAvailableLabel
                                : l10n.adminUsersDriverUnavailableLabel,
                            color: AppColors.background,
                            textColor: AppColors.textSecondary,
                          ),
                        if (user.role == ProfileRole.driver)
                          _StatusChip(
                            label: (assignedVehicleId != null &&
                                    assignedVehicleId!.isNotEmpty)
                                ? l10n.adminDriverVehicleAssignedVehicle(
                                    assignedVehicleId!,
                                  )
                                : l10n.adminDriverVehicleAssignedVehicleEmpty,
                            color: AppColors.background,
                            textColor: AppColors.textSecondary,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (onDelete != null)
                    IconButton(
                      icon: const Icon(Icons.delete_outline),
                      color: Theme.of(context).colorScheme.error,
                      tooltip: l10n.adminUsersDeleteAction,
                      onPressed: onDelete,
                    ),
                  if (onAssignVehicle != null)
                    IconButton(
                      icon: const Icon(Icons.directions_car_outlined),
                      color: AppColors.icon,
                      tooltip: l10n.adminDriverVehicleAssignAction,
                      onPressed: onAssignVehicle,
                    ),
                  if (onViewRatings != null)
                    IconButton(
                      icon: const Icon(Icons.star_outline),
                      color: AppColors.icon,
                      tooltip: l10n.adminDriverRatingsAction,
                      onPressed: onViewRatings,
                    ),
                  const Icon(
                    Icons.edit_outlined,
                    color: AppColors.icon,
                  ),
                ],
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

  String _roleLabel(AppLocalizations l10n, ProfileRole role) {
    switch (role) {
      case ProfileRole.client:
        return l10n.adminUsersRoleClient;
      case ProfileRole.driver:
        return l10n.adminUsersRoleDriver;
      case ProfileRole.admin:
        return l10n.adminUsersRoleAdmin;
    }
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({
    required this.label,
    required this.color,
    required this.textColor,
  });

  final String label;
  final Color color;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s8,
        vertical: AppSpacing.s4,
      ),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AppSpacing.s8),
      ),
      child: Text(
        label,
        style: AppTypography.bodySmall.copyWith(color: textColor),
      ),
    );
  }
}

class _UserAvatar extends StatelessWidget {
  const _UserAvatar({required this.photoProvider});

  final ImageProvider? photoProvider;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppSpacing.s40,
      height: AppSpacing.s40,
      decoration: BoxDecoration(
        color: AppColors.background,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.border),
      ),
      child: photoProvider == null
          ? const Icon(
              Icons.person_outline,
              color: AppColors.icon,
            )
          : ClipOval(
              child: Image(
                image: photoProvider!,
                fit: BoxFit.cover,
              ),
            ),
    );
  }
}
