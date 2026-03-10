import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:local_transport/l10n/app_localizations.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../app/presentation/widgets/settings_action_button.dart';
import '../../../../app/ui/components/list_filters/filter_bar.dart';
import '../../../../app/ui/components/list_filters/filter_results_empty_state.dart';
import '../../../../app/ui/components/list_filters/filters_bottom_sheet.dart';
import '../../../../app/ui/components/scrollable_page_body.dart';
import '../../../../app/ui/components/separated_sliver_list.dart';
import '../../../../core/domain/entities/sort_order.dart';
import '../../domain/entities/audit_action_type.dart';
import '../../domain/entities/audit_entry.dart';
import '../providers/admin_audit_entries_provider.dart';
import '../providers/admin_audit_filter_controller.dart';
import '../providers/admin_audit_filter_state.dart';
import '../widgets/admin_audit_entry_card.dart';
import 'admin_audit_detail_screen.dart';

class AdminAuditScreen extends ConsumerStatefulWidget {
  const AdminAuditScreen({super.key});

  @override
  ConsumerState<AdminAuditScreen> createState() => _AdminAuditScreenState();
}

class _AdminAuditScreenState extends ConsumerState<AdminAuditScreen> {
  late final TextEditingController _adminIdentityController;

  @override
  void initState() {
    super.initState();
    final filter = ref.read(adminAuditFilterProvider);
    _adminIdentityController = TextEditingController(
      text: filter.adminIdentityQuery,
    );
  }

  @override
  void dispose() {
    _adminIdentityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final filter = ref.watch(adminAuditFilterProvider);
    final auditAsync = ref.watch(adminAuditEntriesProvider);

    ref.listen(adminAuditFilterProvider, (previous, next) {
      if (previous?.adminIdentityQuery != next.adminIdentityQuery &&
          _adminIdentityController.text != next.adminIdentityQuery) {
        _adminIdentityController.text = next.adminIdentityQuery;
      }
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l10n.adminAuditTitle),
        actions: [
          SettingsActionButton(tooltip: l10n.settingsAction),
        ],
      ),
      body: SafeArea(
        child: ScrollablePageBody(
          header: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.adminAuditHeadline,
                style: AppTypography.headline,
              ),
              const SizedBox(height: AppSpacing.s8),
              Text(
                l10n.adminAuditDescription,
                style: AppTypography.body,
              ),
              const SizedBox(height: AppSpacing.s24),
              _AuditTopFiltersBar(
                filter: filter,
                onActionTypeChanged: (type) => ref
                    .read(adminAuditFilterProvider.notifier)
                    .updateActionType(type),
                onSortOrderChanged: (sortOrder) => ref
                    .read(adminAuditFilterProvider.notifier)
                    .updateSortOrder(sortOrder),
                onResetFilters: () =>
                    ref.read(adminAuditFilterProvider.notifier).clearFilters(),
                onOpenAdvancedFilters: () => _openAdvancedFiltersSheet(
                  context,
                  filter,
                ),
              ),
              const SizedBox(height: AppSpacing.s24),
              Text(
                l10n.adminAuditResultsTitle,
                style: AppTypography.title,
              ),
              const SizedBox(height: AppSpacing.s12),
            ],
          ),
          contentSlivers: _buildAuditSlivers(
            context,
            l10n,
            auditAsync,
            filter,
            onResetFilters: () =>
                ref.read(adminAuditFilterProvider.notifier).clearFilters(),
            onAdjustFilters: () => _openAdvancedFiltersSheet(context, filter),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildAuditSlivers(
    BuildContext context,
    AppLocalizations l10n,
    AsyncValue<List<AuditEntry>> auditAsync,
    AdminAuditFilterState filter, {
    required VoidCallback onResetFilters,
    required VoidCallback onAdjustFilters,
  }) {
    return auditAsync.when(
      data: (entries) {
        if (entries.isEmpty) {
          return <Widget>[
            _buildStateSliver(
              filter.hasActiveFilters
                  ? FilterResultsEmptyState(
                      onResetFilters: onResetFilters,
                      onAdjustFilters: onAdjustFilters,
                    )
                  : _EmptyState(
                      title: l10n.adminAuditEmptyTitle,
                      description: l10n.adminAuditEmptyDescription,
                    ),
            ),
          ];
        }
        return <Widget>[
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s24),
            sliver: SeparatedSliverList(
              itemCount: entries.length,
              separatorBuilder: (_, _) =>
                  const SizedBox(height: AppSpacing.s12),
              itemBuilder: (context, index) {
                final entry = entries[index];
                return AdminAuditEntryCard(
                  entry: entry,
                  onTap: () => _openDetail(context, entry),
                );
              },
            ),
          ),
        ];
      },
      loading: () => <Widget>[
        _buildStateSliver(
          _LoadingState(
            message: l10n.adminAuditLoadingMessage,
          ),
        ),
      ],
      error: (error, stackTrace) {
        developer.log(
          'Falha ao carregar auditoria administrativa.',
          name: 'AdminAuditScreen',
          error: error,
          stackTrace: stackTrace,
        );
        return <Widget>[
          _buildStateSliver(
            _ErrorState(
              title: l10n.adminAuditErrorTitle,
              actionLabel: l10n.adminAuditErrorAction,
              onRetry: () => ref.invalidate(adminAuditEntriesProvider),
            ),
          ),
        ];
      },
    );
  }

  Widget _buildStateSliver(Widget child) {
    return SliverFillRemaining(
      hasScrollBody: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s24),
        child: child,
      ),
    );
  }

  Future<void> _pickDateRange(
    BuildContext context,
    AdminAuditFilterState filter,
  ) async {
    developer.log(
      'A abrir seletor de datas para auditoria.',
      name: 'AdminAuditScreen',
    );
    final l10n = AppLocalizations.of(context);
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2023, 1, 1),
      lastDate: DateTime.now(),
      initialDateRange: filter.dateRange,
      helpText: l10n.adminAuditFiltersDateLabel,
      confirmText: l10n.adminAuditFiltersDateConfirm,
      cancelText: l10n.adminAuditFiltersDateCancel,
    );
    if (range != null && mounted) {
      ref.read(adminAuditFilterProvider.notifier).updateDateRange(range);
    }
  }

  Future<void> _openAdvancedFiltersSheet(
    BuildContext context,
    AdminAuditFilterState filter,
  ) {
    return FiltersBottomSheet.show(
      context: context,
      title: AppLocalizations.of(context).listFiltersMoreAction,
      child: _AuditFiltersCard(
        filter: filter,
        adminController: _adminIdentityController,
        onActionTypeChanged: (type) =>
            ref.read(adminAuditFilterProvider.notifier).updateActionType(type),
        onDateRangeTap: () => _pickDateRange(context, filter),
        onAdminChanged: (value) => ref
            .read(adminAuditFilterProvider.notifier)
            .updateAdminIdentityQuery(value),
      ),
      onClear: () {
        ref.read(adminAuditFilterProvider.notifier).clearFilters();
        Navigator.of(context).pop();
      },
      onApply: () {
        Navigator.of(context).pop();
      },
    );
  }

  void _openDetail(BuildContext context, AuditEntry entry) {
    developer.log(
      'A abrir detalhe de auditoria ${entry.id}.',
      name: 'AdminAuditScreen',
    );
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AdminAuditDetailScreen(entry: entry),
      ),
    );
  }
}

class _AuditTopFiltersBar extends StatelessWidget {
  const _AuditTopFiltersBar({
    required this.filter,
    required this.onActionTypeChanged,
    required this.onSortOrderChanged,
    required this.onResetFilters,
    required this.onOpenAdvancedFilters,
  });

  final AdminAuditFilterState filter;
  final ValueChanged<AuditActionType?> onActionTypeChanged;
  final ValueChanged<SortOrder> onSortOrderChanged;
  final VoidCallback onResetFilters;
  final VoidCallback onOpenAdvancedFilters;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return FilterBar<SortOrder>(
      quickChips: <FilterBarChipOption<Object>>[
        FilterBarChipOption<Object>(
          value: 'all',
          label: l10n.listFiltersScopeAll,
          isSelected: filter.actionType == null,
        ),
        FilterBarChipOption<Object>(
          value: AuditActionType.balanceAdjustment.name,
          label: l10n.adminAuditFiltersActionTypeBalance,
          isSelected: filter.actionType == AuditActionType.balanceAdjustment,
        ),
        FilterBarChipOption<Object>(
          value: AuditActionType.tariffEdit.name,
          label: l10n.adminAuditFiltersActionTypeTariff,
          isSelected: filter.actionType == AuditActionType.tariffEdit,
        ),
        FilterBarChipOption<Object>(
          value: AuditActionType.tripSurcharge.name,
          label: l10n.adminAuditFiltersActionTypeSurcharge,
          isSelected: filter.actionType == AuditActionType.tripSurcharge,
        ),
      ],
      selectedSort: filter.sortOrder,
      sortOptions: <FilterBarSortOption<SortOrder>>[
        FilterBarSortOption<SortOrder>(
          value: SortOrder.descending,
          label: l10n.listFiltersSortNewest,
        ),
        FilterBarSortOption<SortOrder>(
          value: SortOrder.ascending,
          label: l10n.listFiltersSortOldest,
        ),
      ],
      onChipSelected: (value) {
        if (value == 'all') {
          onActionTypeChanged(null);
          return;
        }
        final actionType = AuditActionType.values
            .cast<AuditActionType?>()
            .firstWhere(
              (item) => item?.name == value.toString(),
              orElse: () => null,
            );
        onActionTypeChanged(actionType);
      },
      hasActiveFilters: filter.hasActiveFilters,
      onResetFilters: onResetFilters,
      onSortSelected: onSortOrderChanged,
      onMoreFiltersPressed: onOpenAdvancedFilters,
    );
  }
}

class _AuditFiltersCard extends StatelessWidget {
  const _AuditFiltersCard({
    required this.filter,
    required this.adminController,
    required this.onActionTypeChanged,
    required this.onDateRangeTap,
    required this.onAdminChanged,
  });

  final AdminAuditFilterState filter;
  final TextEditingController adminController;
  final ValueChanged<AuditActionType?> onActionTypeChanged;
  final VoidCallback onDateRangeTap;
  final ValueChanged<String> onAdminChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final dateFormat = DateFormat.yMMMd(locale);
    final dateLabel =
        '${dateFormat.format(filter.dateRange.start)} — '
        '${dateFormat.format(filter.dateRange.end)}';

    return Container(
      padding: const EdgeInsets.all(AppSpacing.s16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.s16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.adminAuditFiltersTitle,
            style: AppTypography.title,
          ),
          const SizedBox(height: AppSpacing.s12),
          LayoutBuilder(
            builder: (context, constraints) {
              final isNarrow = constraints.maxWidth < 520;
              final actionWidth = isNarrow ? constraints.maxWidth : 240.0;
              final dateWidth = isNarrow ? constraints.maxWidth : 280.0;
              final adminWidth = isNarrow ? constraints.maxWidth : 240.0;
              return Wrap(
                spacing: AppSpacing.s16,
                runSpacing: AppSpacing.s16,
                children: [
                  SizedBox(
                    width: actionWidth,
                    child: DropdownButtonFormField<AuditActionType?>(
                      key: ValueKey(filter.actionType),
                      initialValue: filter.actionType,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: l10n.adminAuditFiltersActionTypeLabel,
                        border: const OutlineInputBorder(),
                      ),
                      items: [
                        DropdownMenuItem(
                          value: null,
                          child: Text(
                            l10n.adminAuditFiltersActionTypeAll,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        DropdownMenuItem(
                          value: AuditActionType.balanceAdjustment,
                          child: Text(
                            l10n.adminAuditFiltersActionTypeBalance,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        DropdownMenuItem(
                          value: AuditActionType.tariffEdit,
                          child: Text(
                            l10n.adminAuditFiltersActionTypeTariff,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        DropdownMenuItem(
                          value: AuditActionType.tripSurcharge,
                          child: Text(
                            l10n.adminAuditFiltersActionTypeSurcharge,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                      onChanged: onActionTypeChanged,
                    ),
                  ),
                  SizedBox(
                    width: dateWidth,
                    child: OutlinedButton(
                      onPressed: onDateRangeTap,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.adminAuditFiltersDateLabel,
                            style: AppTypography.caption,
                          ),
                          const SizedBox(height: AppSpacing.s4),
                          Text(
                            dateLabel,
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.textPrimary,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(
                    width: adminWidth,
                    child: TextFormField(
                      controller: adminController,
                      decoration: InputDecoration(
                        labelText: l10n.adminAuditFiltersAdminLabel,
                        hintText: l10n.adminAuditFiltersAdminHint,
                        border: const OutlineInputBorder(),
                      ),
                      onChanged: onAdminChanged,
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _LoadingState extends StatelessWidget {
  const _LoadingState({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: AppSpacing.s12),
          Text(message, style: AppTypography.bodySmall),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.title,
    required this.description,
  });

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(title, style: AppTypography.title),
          const SizedBox(height: AppSpacing.s8),
          Text(
            description,
            style: AppTypography.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({
    required this.title,
    required this.actionLabel,
    required this.onRetry,
  });

  final String title;
  final String actionLabel;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(title, style: AppTypography.title),
          const SizedBox(height: AppSpacing.s12),
          OutlinedButton(
            onPressed: onRetry,
            child: Text(actionLabel),
          ),
        ],
      ),
    );
  }
}
