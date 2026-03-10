import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
import '../../../../app/presentation/providers/display_currency_controller.dart';
import '../../../../core/domain/value_objects/money.dart';
import '../../../../core/services/currency_formatter.dart';
import '../../../currency/application/providers/currency_fx_domain_providers.dart';
import '../../domain/entities/client_balance_summary.dart';
import '../providers/admin_balance_adjustment_controller.dart';
import '../providers/admin_balance_adjustment_state.dart';
import '../providers/admin_client_balances_provider.dart';
import '../providers/admin_balances_filters_provider.dart';
import '../widgets/admin_balance_adjustment_sheet.dart';
import '../widgets/admin_client_balance_card.dart';

class AdminBalancesScreen extends ConsumerStatefulWidget {
  const AdminBalancesScreen({super.key});

  @override
  ConsumerState<AdminBalancesScreen> createState() =>
      _AdminBalancesScreenState();
}

class _AdminBalancesScreenState extends ConsumerState<AdminBalancesScreen> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final filters = ref.watch(adminBalancesFiltersProvider);
    ref.listen(adminBalanceAdjustmentControllerProvider, (previous, next) {
      if (next.status == AdminBalanceAdjustmentStatus.success) {
        _showSnackBar(context, l10n.adminBalancesAdjustSuccess, isError: false);
        ref.read(adminBalanceAdjustmentControllerProvider.notifier).reset();
      }
      if (next.status == AdminBalanceAdjustmentStatus.error) {
        final message =
            _adjustmentErrorMessage(l10n, next.error) ??
            l10n.adminBalancesAdjustRequestFailed;
        _showSnackBar(
          context,
          message,
          isError: true,
        );
      }
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l10n.adminBalancesTitle),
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
                l10n.adminBalancesHeadline,
                style: AppTypography.headline,
              ),
              const SizedBox(height: AppSpacing.s8),
              Text(
                l10n.adminBalancesDescription,
                style: AppTypography.body,
              ),
              const SizedBox(height: AppSpacing.s16),
              _BalancesTopFiltersBar(
                filters: filters,
                onSearchChanged: ref
                    .read(adminBalancesFiltersProvider.notifier)
                    .updateSearchQuery,
                onRiskChipSelected: _handleRiskChipSelection,
                onSortChanged: ref
                    .read(adminBalancesFiltersProvider.notifier)
                    .updateSort,
                onResetFilters: () =>
                    ref.read(adminBalancesFiltersProvider.notifier).reset(),
                onOpenAdvancedFilters: () =>
                    _openAdvancedFiltersSheet(context, filters),
              ),
              const SizedBox(height: AppSpacing.s24),
              Text(
                l10n.adminBalancesListTitle,
                style: AppTypography.title,
              ),
              const SizedBox(height: AppSpacing.s12),
            ],
          ),
          contentSlivers: _buildBalancesSlivers(
            l10n,
            filters: filters,
            onResetFilters: () =>
                ref.read(adminBalancesFiltersProvider.notifier).reset(),
            onAdjustFilters: () => _openAdvancedFiltersSheet(context, filters),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildBalancesSlivers(
    AppLocalizations l10n, {
    required AdminBalancesFiltersState filters,
    required VoidCallback onResetFilters,
    required VoidCallback onAdjustFilters,
  }) {
    final balancesAsync = ref.watch(adminClientBalancesProvider);

    return balancesAsync.when(
      data: (balances) {
        final filteredBalances = _applyFilters(balances, filters);
        if (filteredBalances.isEmpty) {
          return <Widget>[
            _buildStateSliver(
              filters.hasActiveFilters
                  ? FilterResultsEmptyState(
                      onResetFilters: onResetFilters,
                      onAdjustFilters: onAdjustFilters,
                    )
                  : _EmptyState(
                      title: l10n.adminBalancesEmptyTitle,
                      description: l10n.adminBalancesEmptyDescription,
                    ),
            ),
          ];
        }
        return <Widget>[
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s24),
            sliver: SeparatedSliverList(
              itemCount: filteredBalances.length,
              separatorBuilder: (_, _) =>
                  const SizedBox(height: AppSpacing.s12),
              itemBuilder: (context, index) {
                final summary = filteredBalances[index];
                return AdminClientBalanceCard(
                  summary: summary,
                  onAdjust: () => _openAdjustmentSheet(context, summary),
                );
              },
            ),
          ),
        ];
      },
      loading: () => <Widget>[
        _buildStateSliver(
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: AppSpacing.s12),
                Text(
                  l10n.adminBalancesLoadingMessage,
                  style: AppTypography.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ],
      error: (error, stackTrace) {
        developer.log(
          'Falha ao carregar saldos.',
          name: 'AdminBalancesScreen',
          error: error,
          stackTrace: stackTrace,
        );
        return <Widget>[
          _buildStateSliver(
            _ErrorState(
              title: l10n.adminBalancesLoadErrorTitle,
              actionLabel: l10n.adminBalancesLoadErrorAction,
              onRetry: () => ref.invalidate(adminClientBalancesProvider),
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

  List<ClientBalanceSummary> _applyFilters(
    List<ClientBalanceSummary> balances,
    AdminBalancesFiltersState filters,
  ) {
    final query = _normalize(filters.searchQuery);
    final filtered =
        balances
            .where((summary) {
              if (!_matchesRisk(summary, filters.risk)) {
                return false;
              }
              if (!_matchesClientStatus(summary, filters.clientStatus)) {
                return false;
              }
              if (query.isEmpty) {
                return true;
              }
              return _matchesSearch(summary, query);
            })
            .toList(growable: false)
          ..sort((left, right) => _compareSummaries(left, right, filters.sort));
    return filtered;
  }

  bool _matchesRisk(
    ClientBalanceSummary summary,
    AdminBalancesRiskFilter risk,
  ) {
    switch (risk) {
      case AdminBalancesRiskFilter.all:
        return true;
      case AdminBalancesRiskFilter.negative:
        return summary.balanceMinor < 0;
      case AdminBalancesRiskFilter.overLimit:
        return summary.isOverDebtLimit;
    }
  }

  bool _matchesClientStatus(
    ClientBalanceSummary summary,
    AdminBalancesClientStatusFilter status,
  ) {
    switch (status) {
      case AdminBalancesClientStatusFilter.all:
        return true;
      case AdminBalancesClientStatusFilter.active:
        return summary.profile.isActive;
      case AdminBalancesClientStatusFilter.inactive:
        return !summary.profile.isActive;
    }
  }

  bool _matchesSearch(ClientBalanceSummary summary, String query) {
    final values = <String>[
      summary.profile.id,
      summary.profile.name,
      summary.profile.phone,
      summary.profile.email,
    ];
    return values.any((value) => _normalize(value).contains(query));
  }

  int _compareSummaries(
    ClientBalanceSummary left,
    ClientBalanceSummary right,
    AdminBalancesSortOption sort,
  ) {
    switch (sort) {
      case AdminBalancesSortOption.nameAscending:
        return _displayName(left).compareTo(_displayName(right));
      case AdminBalancesSortOption.nameDescending:
        return _displayName(right).compareTo(_displayName(left));
      case AdminBalancesSortOption.balanceAscending:
        return left.balanceMinor.compareTo(right.balanceMinor);
      case AdminBalancesSortOption.balanceDescending:
        return right.balanceMinor.compareTo(left.balanceMinor);
    }
  }

  String _displayName(ClientBalanceSummary summary) {
    final name = summary.profile.name.trim();
    if (name.isNotEmpty) {
      return name.toLowerCase();
    }
    return summary.profile.email.trim().toLowerCase();
  }

  String _normalize(String? value) {
    if (value == null) {
      return '';
    }
    return value.trim().toLowerCase();
  }

  void _handleRiskChipSelection(Object value) {
    final notifier = ref.read(adminBalancesFiltersProvider.notifier);
    switch (value) {
      case 'negative':
        notifier.updateRisk(AdminBalancesRiskFilter.negative);
        return;
      case 'overLimit':
        notifier.updateRisk(AdminBalancesRiskFilter.overLimit);
        return;
      default:
        notifier.updateRisk(AdminBalancesRiskFilter.all);
        return;
    }
  }

  Future<void> _openAdvancedFiltersSheet(
    BuildContext context,
    AdminBalancesFiltersState filters,
  ) {
    final l10n = AppLocalizations.of(context);
    var selectedStatus = filters.clientStatus;
    return FiltersBottomSheet.show(
      context: context,
      title: l10n.listFiltersMoreAction,
      child: StatefulBuilder(
        builder: (context, setState) {
          return DropdownButtonFormField<AdminBalancesClientStatusFilter>(
            initialValue: selectedStatus,
            decoration: InputDecoration(
              labelText: l10n.listFiltersStatusLabel,
              border: const OutlineInputBorder(),
            ),
            items: [
              DropdownMenuItem(
                value: AdminBalancesClientStatusFilter.all,
                child: Text(l10n.listFiltersScopeAll),
              ),
              DropdownMenuItem(
                value: AdminBalancesClientStatusFilter.active,
                child: Text(l10n.adminUsersActiveLabel),
              ),
              DropdownMenuItem(
                value: AdminBalancesClientStatusFilter.inactive,
                child: Text(l10n.adminUsersInactiveLabel),
              ),
            ],
            onChanged: (value) {
              if (value == null) {
                return;
              }
              setState(() => selectedStatus = value);
            },
          );
        },
      ),
      onClear: () {
        ref.read(adminBalancesFiltersProvider.notifier).reset();
        Navigator.of(context).pop();
      },
      onApply: () {
        ref
            .read(adminBalancesFiltersProvider.notifier)
            .updateClientStatus(selectedStatus);
        Navigator.of(context).pop();
      },
    );
  }

  void _openAdjustmentSheet(
    BuildContext context,
    ClientBalanceSummary summary,
  ) {
    developer.log(
      'A abrir ajuste para ${summary.profile.id}.',
      name: 'AdminBalancesScreen',
    );
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Consumer(
          builder: (context, ref, _) {
            final state = ref.watch(adminBalanceAdjustmentControllerProvider);
            final selectedCurrency =
                ref.watch(displayCurrencyControllerProvider).valueOrNull ??
                CurrencyCode.cve;
            final fxSnapshot = ref
                .watch(currencyFxSnapshotProvider)
                .valueOrNull;
            final locale = Localizations.localeOf(context).toString();
            return AdminBalanceAdjustmentSheet(
              clientName: summary.profile.name.isNotEmpty
                  ? summary.profile.name
                  : AppLocalizations.of(context).adminBalancesAnonymousClient,
              clientId: summary.profile.id,
              selectedCurrency: selectedCurrency,
              buildEurEquivalent: (amountText) {
                final eurMinor = ref
                    .read(adminBalanceAdjustmentControllerProvider.notifier)
                    .previewEurMinor(
                      amountText: amountText,
                      inputCurrency: selectedCurrency,
                      snapshot: fxSnapshot,
                    );
                if (eurMinor == null) {
                  return null;
                }
                return euroCurrencyFormatter.formatMinor(
                  eurMinor,
                  locale: locale,
                  sourceCurrency: CurrencyCode.eur,
                  currency: CurrencyCode.eur,
                );
              },
              isSubmitting: state.isLoading,
              errorMessage: _adjustmentErrorMessage(
                AppLocalizations.of(context),
                state.error,
              ),
              onSubmit:
                  ({
                    required String amountText,
                    required String reason,
                    required bool isCredit,
                  }) {
                    return ref
                        .read(
                          adminBalanceAdjustmentControllerProvider.notifier,
                        )
                        .submitAdjustment(
                          clientId: summary.profile.id,
                          clientDisplayName: summary.profile.name,
                          clientEmail: summary.profile.email,
                          amountText: amountText,
                          reason: reason,
                          isCredit: isCredit,
                          inputCurrency: selectedCurrency,
                        );
                  },
            );
          },
        );
      },
    );
  }

  void _showSnackBar(
    BuildContext context,
    String message, {
    required bool isError,
  }) {
    final color = isError
        ? Theme.of(context).colorScheme.error
        : Theme.of(context).colorScheme.primary;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
      ),
    );
  }

  String? _adjustmentErrorMessage(
    AppLocalizations l10n,
    AdminBalanceAdjustmentError? error,
  ) {
    switch (error) {
      case AdminBalanceAdjustmentError.missingFields:
        return l10n.adminBalancesAdjustMissingFields;
      case AdminBalanceAdjustmentError.invalidAmount:
        return l10n.adminBalancesAdjustInvalidAmount;
      case AdminBalanceAdjustmentError.missingFx:
        return l10n.adminBalancesAdjustMissingFx;
      case AdminBalanceAdjustmentError.missingAdmin:
        return l10n.adminBalancesAdjustMissingAdmin;
      case AdminBalanceAdjustmentError.requestFailed:
        return l10n.adminBalancesAdjustRequestFailed;
      case null:
        return null;
    }
  }
}

class _BalancesTopFiltersBar extends StatelessWidget {
  const _BalancesTopFiltersBar({
    required this.filters,
    required this.onSearchChanged,
    required this.onRiskChipSelected,
    required this.onSortChanged,
    required this.onResetFilters,
    required this.onOpenAdvancedFilters,
  });

  final AdminBalancesFiltersState filters;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<Object> onRiskChipSelected;
  final ValueChanged<AdminBalancesSortOption> onSortChanged;
  final VoidCallback onResetFilters;
  final VoidCallback onOpenAdvancedFilters;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return FilterBar<AdminBalancesSortOption>(
      searchValue: filters.searchQuery,
      searchHint: l10n.listFiltersSearchAdminBalancesHint,
      onSearchChanged: onSearchChanged,
      quickChips: <FilterBarChipOption<Object>>[
        FilterBarChipOption<Object>(
          value: 'all',
          label: l10n.listFiltersScopeAll,
          isSelected: filters.risk == AdminBalancesRiskFilter.all,
        ),
        FilterBarChipOption<Object>(
          value: 'negative',
          label: l10n.listFiltersDebtNegative,
          isSelected: filters.risk == AdminBalancesRiskFilter.negative,
        ),
        FilterBarChipOption<Object>(
          value: 'overLimit',
          label: l10n.listFiltersDebtOverLimit,
          isSelected: filters.risk == AdminBalancesRiskFilter.overLimit,
        ),
      ],
      selectedSort: filters.sort,
      sortOptions: <FilterBarSortOption<AdminBalancesSortOption>>[
        FilterBarSortOption<AdminBalancesSortOption>(
          value: AdminBalancesSortOption.nameAscending,
          label: l10n.listFiltersSortAlphabetical,
        ),
        FilterBarSortOption<AdminBalancesSortOption>(
          value: AdminBalancesSortOption.nameDescending,
          label: l10n.listFiltersSortReverseAlphabetical,
        ),
        FilterBarSortOption<AdminBalancesSortOption>(
          value: AdminBalancesSortOption.balanceDescending,
          label: l10n.listFiltersSortHighestBalance,
        ),
        FilterBarSortOption<AdminBalancesSortOption>(
          value: AdminBalancesSortOption.balanceAscending,
          label: l10n.listFiltersSortLowestBalance,
        ),
      ],
      hasActiveFilters: filters.hasActiveFilters,
      onResetFilters: onResetFilters,
      onChipSelected: onRiskChipSelected,
      onSortSelected: onSortChanged,
      onMoreFiltersPressed: onOpenAdvancedFilters,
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
