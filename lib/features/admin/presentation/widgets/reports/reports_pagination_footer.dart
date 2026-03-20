import 'package:flutter/material.dart';

import '../../../../../app/theme/app_spacing.dart';
import '../../../../../app/theme/app_typography.dart';
import '../../../../../l10n/app_localizations.dart';

class ReportsPaginationFooter extends StatelessWidget {
  const ReportsPaginationFooter({
    required this.isLoadingMore,
    required this.hasMore,
    required this.onLoadMore,
    this.partialExportNote,
    super.key,
  });

  final bool isLoadingMore;
  final bool hasMore;
  final Future<void> Function() onLoadMore;
  final String? partialExportNote;

  @override
  Widget build(BuildContext context) {
    if (isLoadingMore) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: AppSpacing.s16),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (!hasMore && (partialExportNote == null || partialExportNote!.isEmpty)) {
      return const SizedBox(height: AppSpacing.s4);
    }
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.s8),
      child: Column(
        children: [
          if (hasMore)
            OutlinedButton(
              onPressed: () => onLoadMore(),
              child: Text(
                AppLocalizations.of(context).listFiltersLoadMoreAction,
              ),
            ),
          if (partialExportNote != null && partialExportNote!.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.s8),
            Text(
              partialExportNote!,
              style: AppTypography.caption,
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}
