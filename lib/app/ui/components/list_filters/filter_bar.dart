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

class FilterBar<T> extends StatefulWidget {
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
  State<FilterBar<T>> createState() => _FilterBarState<T>();
}

class _FilterBarState<T> extends State<FilterBar<T>> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.searchValue ?? '');
  }

  @override
  void didUpdateWidget(covariant FilterBar<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    final nextSearchValue = widget.searchValue ?? '';
    if (_searchController.text == nextSearchValue) {
      return;
    }
    _searchController.value = _searchController.value.copyWith(
      text: nextSearchValue,
      selection: _buildSyncedSelection(
        currentSelection: _searchController.selection,
        nextText: nextSearchValue,
      ),
      composing: TextRange.empty,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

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
          if (widget.onSearchChanged != null)
            TextFormField(
              controller: _searchController,
              keyboardType: TextInputType.text,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: widget.searchHint,
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppSpacing.s12),
                ),
                suffixIcon: _searchController.text.trim().isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: _handleClearSearch,
                      )
                    : null,
              ),
              onChanged: _handleSearchChanged,
            ),
          if (widget.onSearchChanged != null)
            const SizedBox(height: AppSpacing.s12),
          Wrap(
            spacing: AppSpacing.s8,
            runSpacing: AppSpacing.s8,
            children: widget.quickChips
                .map(
                  (chip) => ChoiceChip(
                    label: Text(chip.label),
                    selected: chip.isSelected,
                    onSelected: (_) => widget.onChipSelected(chip.value),
                  ),
                )
                .toList(growable: false),
          ),
          const SizedBox(height: AppSpacing.s12),
          LayoutBuilder(
            builder: (context, constraints) {
              final sortButton = PopupMenuButton<T>(
                onSelected: widget.onSortSelected,
                itemBuilder: (context) => widget.sortOptions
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
                onPressed: widget.onMoreFiltersPressed,
                icon: const Icon(Icons.tune),
                label: Text(l10n.listFiltersMoreAction),
              );
              final resetFiltersButton = TextButton.icon(
                onPressed: widget.onResetFilters,
                icon: const Icon(Icons.restart_alt),
                label: Text(l10n.listFiltersResetAction),
              );
              final shouldStackActions =
                  constraints.maxWidth < (widget.hasActiveFilters ? 520 : 360);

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
                        if (widget.hasActiveFilters &&
                            widget.onResetFilters != null)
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
                  if (widget.hasActiveFilters &&
                      widget.onResetFilters != null) ...<Widget>[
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

  void _handleSearchChanged(String value) {
    setState(() {});
    widget.onSearchChanged?.call(value);
  }

  void _handleClearSearch() {
    if (_searchController.text.isEmpty) {
      return;
    }
    _searchController.value = _searchController.value.copyWith(
      text: '',
      selection: const TextSelection.collapsed(offset: 0),
      composing: TextRange.empty,
    );
    setState(() {});
    widget.onSearchChanged?.call('');
  }

  TextSelection _buildSyncedSelection({
    required TextSelection currentSelection,
    required String nextText,
  }) {
    if (!currentSelection.isValid) {
      return TextSelection.collapsed(offset: nextText.length);
    }
    final maxOffset = nextText.length;
    final baseOffset = currentSelection.baseOffset.clamp(0, maxOffset);
    final extentOffset = currentSelection.extentOffset.clamp(0, maxOffset);
    return TextSelection(
      baseOffset: baseOffset,
      extentOffset: extentOffset,
      affinity: currentSelection.affinity,
      isDirectional: currentSelection.isDirectional,
    );
  }

  String _selectedSortLabel() {
    for (final option in widget.sortOptions) {
      if (option.value == widget.selectedSort) {
        return option.label;
      }
    }
    return widget.sortOptions.isEmpty ? '' : widget.sortOptions.first.label;
  }
}
