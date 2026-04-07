import 'package:flutter/material.dart';
import 'package:local_transport/l10n/app_localizations.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/services/currency_formatter.dart';
import '../../domain/entities/admin_transport_type.dart';

class AdminTransportTypeCard extends StatelessWidget {
  const AdminTransportTypeCard({
    required this.type,
    required this.onEdit,
    super.key,
  });

  final AdminTransportType type;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final formattedBaseFare = type.baseFare == null
        ? null
        : euroCurrencyFormatter.formatMoney(type.baseFare!, locale: locale);
    final formattedPackageMultiplier =
        (type.packagePriceMultiplierBasisPoints / 10000).toStringAsFixed(2);
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.s12),
        side: const BorderSide(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    type.name,
                    style: AppTypography.title,
                  ),
                  if (formattedBaseFare != null) ...[
                    const SizedBox(height: AppSpacing.s8),
                    Text(
                      '${l10n.adminTransportTypesBaseFareLabel}: '
                      '$formattedBaseFare',
                      style: AppTypography.bodySmall,
                    ),
                  ],
                  const SizedBox(height: AppSpacing.s8),
                  Text(
                    'Ajuste package: ${formattedPackageMultiplier}x',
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
            const SizedBox(width: AppSpacing.s12),
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              color: AppColors.icon,
              tooltip: l10n.adminTransportTypesEditCardAction,
              onPressed: onEdit,
            ),
          ],
        ),
      ),
    );
  }
}
