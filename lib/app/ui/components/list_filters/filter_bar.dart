import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_typography.dart';

class FilterBarChipOption<T> {
  const FilterBarChipOption({
    required this.value,
    required this.label,
    required this.isSelected,
  });

  final T value;
  final String label;
  final bool isSelected;
}

class FilterBarSortOption<T> {
  const FilterBarSortOption({
    required this.value,
    required this.label,
  });

  final T value;
  final String label;
}

class FilterBar<T> extends StatelessWidget {
  const FilterBar({
    required this.quickChips,
    required this.selectedSort,
    required this.sortOptions,
    required this.onChipSelected,
    required this.onSortSelected,
    required this.onMoreFiltersPressed,
    this.searchValue,
    this.searchHint,
    this.onSearchChanged,
    this.hasActiveFilters = false,
    this.onResetFilters,
    super.key,
  });

  final String? searchValue;
  final String? searchHint;
  final ValueChanged<String>? onSearchChanged;
  final List<FilterBarChipOption<Object>> quickChips;
  final T selectedSort;
  final List<FilterBarSortOption<T>> sortOptions;
  final ValueChanged<Object> onChipSelected;
  final ValueChanged<T> onSortSelected;
  final VoidCallback onMoreFiltersPressed;
  final bool hasActiveFilters;
  final VoidCallback? onResetFilters;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.s16),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (onSearchChanged != null)
            TextFormField(
              key: ValueKey(searchValue ?? ''),
              initialValue: searchValue ?? '',
              keyboardType: TextInputType.text,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: searchHint,
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppSpacing.s12),
                ),
                suffixIcon: (searchValue ?? '').trim().isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () => onSearchChanged!.call(''),
                      )
                    : null,
              ),
              onChanged: onSearchChanged,
            ),
          if (onSearchChanged != null) const SizedBox(height: AppSpacing.s12),
          Wrap(
            spacing: AppSpacing.s8,
            runSpacing: AppSpacing.s8,
            children: quickChips
                .map(
                  (chip) => ChoiceChip(
                    label: Text(chip.label),
                    selected: chip.isSelected,
                    onSelected: (_) => onChipSelected(chip.value),
                  ),
                )
                .toList(growable: false),
          ),
          const SizedBox(height: AppSpacing.s12),
          LayoutBuilder(
            builder: (context, constraints) {
              final sortButton = PopupMenuButton<T>(
                onSelected: onSortSelected,
                itemBuilder: (context) => sortOptions
                    .map(
                      (option) => PopupMenuItem<T>(
                        value: option.value,
                        child: Text(option.label),
                      ),
                    )
                    .toList(growable: false),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s12,
                    vertical: AppSpacing.s8,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.divider),
                    borderRadius: BorderRadius.circular(AppSpacing.s12),
                  ),
                  child: Row(
                    children: <Widget>[
                      const Icon(Icons.swap_vert, size: 20),
                      const SizedBox(width: AppSpacing.s8),
                      Expanded(
                        child: Text(
                          _selectedSortLabel(),
                          style: AppTypography.bodySmall,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const Icon(Icons.keyboard_arrow_down),
                    ],
                  ),
                ),
              );
              final moreFiltersButton = OutlinedButton.icon(
                onPressed: onMoreFiltersPressed,
                icon: const Icon(Icons.tune),
                label: Text(l10n.listFiltersMoreAction),
              );
              final resetFiltersButton = TextButton.icon(
                onPressed: onResetFilters,
                icon: const Icon(Icons.restart_alt),
                label: Text(l10n.listFiltersResetAction),
              );
              final shouldStackActions =
                  constraints.maxWidth < (hasActiveFilters ? 520 : 360);

              if (shouldStackActions) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    sortButton,
                    const SizedBox(height: AppSpacing.s8),
                    Wrap(
                      spacing: AppSpacing.s8,
                      runSpacing: AppSpacing.s8,
                      children: <Widget>[
                        if (hasActiveFilters && onResetFilters != null)
                          resetFiltersButton,
                        moreFiltersButton,
                      ],
                    ),
                  ],
                );
              }

              return Row(
                children: <Widget>[
                  Expanded(child: sortButton),
                  if (hasActiveFilters && onResetFilters != null) ...<Widget>[
                    const SizedBox(width: AppSpacing.s8),
                    resetFiltersButton,
                  ],
                  const SizedBox(width: AppSpacing.s8),
                  moreFiltersButton,
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  String _selectedSortLabel() {
    for (final option in sortOptions) {
      if (option.value == selectedSort) {
        return option.label;
      }
    }
    return sortOptions.isEmpty ? '' : sortOptions.first.label;
  }
}
