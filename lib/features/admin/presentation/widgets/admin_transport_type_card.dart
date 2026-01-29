import 'package:flutter/material.dart';
import 'package:local_transport/l10n/app_localizations.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../domain/entities/admin_transport_type.dart';

class AdminTransportTypeCard extends StatelessWidget {
  const AdminTransportTypeCard({
    required this.type,
    super.key,
  });

  final AdminTransportType type;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.s12),
        side: const BorderSide(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              type.name,
              style: AppTypography.title,
            ),
            const SizedBox(height: AppSpacing.s4),
            Text(
              '${l10n.adminTransportTypesIdLabel}: ${type.id}',
              style: AppTypography.bodySmall,
            ),
            const SizedBox(height: AppSpacing.s8),
            Text(
              '${l10n.adminTransportTypesMultiplierLabel}: ${type.multiplier.toStringAsFixed(2)}',
              style: AppTypography.bodySmall,
            ),
            if (type.description.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.s8),
              Text(
                type.description,
                style: AppTypography.bodySmall,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
