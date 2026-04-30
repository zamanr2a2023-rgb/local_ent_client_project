import 'package:flutter/material.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/services/currency_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/trip_package.dart';
import 'trip_package_cover_image.dart';
import 'trip_package_info_tag.dart';

enum TripPackageManagementAction {
  toggleActive,
  archive,
  delete,
}

class TripPackageManagementCard extends StatelessWidget {
  const TripPackageManagementCard({
    required this.package,
    required this.isSubmitting,
    required this.onEdit,
    required this.onToggleActive,
    required this.onArchive,
    required this.onDelete,
    super.key,
  });

  final TripPackage package;
  final bool isSubmitting;
  final VoidCallback onEdit;
  final VoidCallback onToggleActive;
  final VoidCallback onArchive;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final l10n = AppLocalizations.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Stack(
              children: <Widget>[
                TripPackageCoverImage(
                  imageUrl: package.photoUrl,
                  height: 180,
                  width: double.infinity,
                ),
                Positioned(
                  top: AppSpacing.s8,
                  right: AppSpacing.s8,
                  child: PopupMenuButton<TripPackageManagementAction>(
                    onSelected: (value) {
                      switch (value) {
                        case TripPackageManagementAction.toggleActive:
                          onToggleActive();
                        case TripPackageManagementAction.archive:
                          onArchive();
                        case TripPackageManagementAction.delete:
                          onDelete();
                      }
                    },
                    itemBuilder: (context) =>
                        <PopupMenuEntry<TripPackageManagementAction>>[
                          PopupMenuItem<TripPackageManagementAction>(
                            value: TripPackageManagementAction.toggleActive,
                            child: Text(
                              package.isActive
                                  ? l10n.tripPackageManagementDeactivateSalesAction
                                  : l10n.tripPackageManagementActivateSalesAction,
                            ),
                          ),
                          PopupMenuItem<TripPackageManagementAction>(
                            value: TripPackageManagementAction.archive,
                            child: Text(
                              l10n.tripPackageManagementArchiveAction,
                            ),
                          ),
                          PopupMenuItem<TripPackageManagementAction>(
                            value: TripPackageManagementAction.delete,
                            child: Text(l10n.tripPackageManagementDeleteAction),
                          ),
                        ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s12),
            Text(package.name, style: AppTypography.title),
            const SizedBox(height: AppSpacing.s4),
            Text(package.destination.address, style: AppTypography.label),
            const SizedBox(height: AppSpacing.s8),
            Text(
              package.description,
              style: AppTypography.bodySmall,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: AppSpacing.s12),
            Wrap(
              spacing: AppSpacing.s8,
              runSpacing: AppSpacing.s8,
              children: <Widget>[
                TripPackageInfoTag(
                  label: euroCurrencyFormatter.formatMoney(
                    package.price,
                    locale: locale,
                  ),
                ),
                TripPackageInfoTag(
                  label: package.isArchived
                      ? l10n.tripPackageManagementArchivedChip
                      : package.isActive
                      ? l10n.tripPackageManagementSalesActiveLabel
                      : l10n.tripPackageManagementSalesBlockedChip,
                ),
                TripPackageInfoTag(
                  label: l10n.tripPackageManagementTransportTypesCount(
                    package.allowedTransportTypes.length,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s16),
            Wrap(
              spacing: AppSpacing.s8,
              runSpacing: AppSpacing.s8,
              children: package.allowedTransportTypes
                  .map((transportType) => Chip(label: Text(transportType.name)))
                  .toList(growable: false),
            ),
            const SizedBox(height: AppSpacing.s16),
            FilledButton(
              onPressed: isSubmitting ? null : onEdit,
              child: Text(l10n.tripPackageManagementEditAction),
            ),
          ],
        ),
      ),
    );
  }
}
