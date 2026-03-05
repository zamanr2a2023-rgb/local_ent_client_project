import 'package:flutter/material.dart';
import 'package:local_transport/l10n/app_localizations.dart';

import '../../../../app/ui/components/identity/identity_avatar.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../auth/domain/entities/profile_role.dart';
import '../models/admin_driver_card_presentation.dart';

class AdminUserCard extends StatelessWidget {
  const AdminUserCard({
    required this.presentation,
    required this.onTap,
    this.onAssignVehicle,
    this.onDelete,
    this.onViewRatings,
    this.onViewTechnicalDetails,
    super.key,
  });

  final AdminDriverCardPresentation presentation;
  final VoidCallback onTap;
  final VoidCallback? onAssignVehicle;
  final VoidCallback? onDelete;
  final VoidCallback? onViewRatings;
  final VoidCallback? onViewTechnicalDetails;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final statusColor = presentation.isActive
        ? AppColors.success
        : Theme.of(context).colorScheme.error;
    final availabilityColor = (presentation.driverAvailability ?? false)
        ? AppColors.brand
        : AppColors.warning;
    final roleLabel = _roleLabel(l10n, presentation.role);
    final availabilityLabel = (presentation.driverAvailability ?? false)
        ? l10n.adminUsersDriverAvailableLabel
        : l10n.adminUsersDriverUnavailableLabel;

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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IdentityAvatar(
                displayName: presentation.displayName,
                photoUrl: presentation.photoUrl,
                size: AppSpacing.s48,
              ),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      presentation.displayName,
                      style: AppTypography.title,
                    ),
                    if (presentation.contactLine?.trim().isNotEmpty ??
                        false) ...[
                      const SizedBox(height: AppSpacing.s4),
                      Text(
                        presentation.contactLine!,
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.s4),
                    Wrap(
                      spacing: AppSpacing.s8,
                      runSpacing: AppSpacing.s4,
                      children: [
                        _SemanticChip(
                          label: roleLabel,
                          icon: Icons.badge_outlined,
                          color: AppColors.background,
                          textColor: AppColors.textSecondary,
                        ),
                        _SemanticChip(
                          label: presentation.isActive
                              ? l10n.adminUsersActiveLabel
                              : l10n.adminUsersInactiveLabel,
                          icon: presentation.isActive
                              ? Icons.check_circle_outline
                              : Icons.block_outlined,
                          color: statusColor.withValues(alpha: 0.12),
                          textColor: statusColor,
                        ),
                        if (presentation.hasOpenPasswordHelp)
                          _SemanticChip(
                            label: l10n.adminUsersPasswordHelpOpenLabel,
                            icon: Icons.lock_reset_outlined,
                            color: AppColors.warning.withValues(alpha: 0.12),
                            textColor: AppColors.warning,
                          ),
                        if (!presentation.hasOpenPasswordHelp &&
                            presentation.hasResolvedPasswordHelp)
                          _SemanticChip(
                            label: l10n.adminUsersPasswordHelpResolvedLabel,
                            icon: Icons.verified_outlined,
                            color: AppColors.success.withValues(alpha: 0.12),
                            textColor: AppColors.success,
                          ),
                        if (presentation.role == ProfileRole.driver)
                          _SemanticChip(
                            label: availabilityLabel,
                            icon: (presentation.driverAvailability ?? false)
                                ? Icons.flash_on_outlined
                                : Icons.pause_circle_outline,
                            color: availabilityColor.withValues(alpha: 0.12),
                            textColor: availabilityColor,
                          ),
                        if (presentation.role == ProfileRole.driver)
                          _SemanticChip(
                            label: presentation.vehicleLabel,
                            icon: presentation.hasAssignedVehicle
                                ? Icons.directions_car_outlined
                                : Icons.no_transfer_outlined,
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
                  if (onViewTechnicalDetails != null)
                    IconButton(
                      icon: const Icon(Icons.info_outline),
                      color: AppColors.icon,
                      tooltip: l10n.technicalDetailsTitle,
                      onPressed: onViewTechnicalDetails,
                    ),
                  const Icon(Icons.edit_outlined, color: AppColors.icon),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _roleLabel(AppLocalizations l10n, ProfileRole role) {
    switch (role) {
      case ProfileRole.client:
        return l10n.adminUsersRoleClient;
      case ProfileRole.driver:
        return l10n.adminUsersRoleDriver;
      case ProfileRole.manager:
        return l10n.adminUsersRoleManager;
      case ProfileRole.admin:
        return l10n.adminUsersRoleAdmin;
    }
  }
}

class _SemanticChip extends StatelessWidget {
  const _SemanticChip({
    required this.label,
    required this.icon,
    required this.color,
    required this.textColor,
  });

  final String label;
  final IconData icon;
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
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(
            icon,
            size: 14,
            color: textColor,
          ),
          const SizedBox(width: AppSpacing.s4),
          Text(
            label,
            style: AppTypography.bodySmall.copyWith(color: textColor),
          ),
        ],
      ),
    );
  }
}
