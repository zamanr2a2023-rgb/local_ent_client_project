import 'package:flutter/material.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../app/ui/components/technical_details/technical_details_section.dart';
import '../../../../l10n/app_localizations.dart';
import '../models/admin_driver_card_presentation.dart';

class AdminDriverTechnicalDetailsSheet extends StatelessWidget {
  const AdminDriverTechnicalDetailsSheet({
    required this.presentation,
    super.key,
  });

  final AdminDriverCardPresentation presentation;

  static Future<void> show(
    BuildContext context, {
    required AdminDriverCardPresentation presentation,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) =>
          AdminDriverTechnicalDetailsSheet(presentation: presentation),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    l10n.technicalDetailsTitle,
                    style: AppTypography.title,
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(l10n.closeActionLabel),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s12),
            TechnicalDetailsSection(
              title: l10n.technicalDetailsTitle,
              items: <TechnicalDetailItem>[
                TechnicalDetailItem(
                  label: l10n.technicalDetailsDriverIdLabel,
                  value: presentation.userId,
                ),
                TechnicalDetailItem(
                  label: l10n.technicalDetailsVehicleIdLabel,
                  value: presentation.assignedVehicleId ?? '',
                ),
              ],
              copyTooltip: l10n.technicalDetailsCopyTooltip,
              copiedMessage: l10n.technicalDetailsCopiedMessage,
            ),
          ],
        ),
      ),
    );
  }
}
