import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../contextual_state_view.dart';

class FilterResultsEmptyState extends StatelessWidget {
  const FilterResultsEmptyState({
    required this.onResetFilters,
    required this.onAdjustFilters,
    super.key,
  });

  final VoidCallback onResetFilters;
  final VoidCallback onAdjustFilters;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ContextualStateView(
      icon: Icons.search_off,
      title: l10n.listFiltersNoResultsTitle,
      message: l10n.listFiltersNoResultsDescription,
      primaryActionLabel: l10n.listFiltersResetAction,
      onPrimaryAction: onResetFilters,
      secondaryActionLabel: l10n.listFiltersAdjustAction,
      onSecondaryAction: onAdjustFilters,
    );
  }
}
