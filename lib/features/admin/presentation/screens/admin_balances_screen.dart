import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_transport/l10n/app_localizations.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../app/presentation/widgets/settings_action_button.dart';
import '../../../../app/presentation/providers/display_currency_controller.dart';
import '../../../../core/domain/value_objects/money.dart';
import '../../../../core/services/currency_formatter.dart';
import '../../../currency/application/providers/currency_fx_domain_providers.dart';
import '../../domain/entities/client_balance_summary.dart';
import '../providers/admin_balance_adjustment_controller.dart';
import '../providers/admin_balance_adjustment_state.dart';
import '../providers/admin_client_balances_provider.dart';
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
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s24),
          child: Column(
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
              const SizedBox(height: AppSpacing.s24),
              Text(
                l10n.adminBalancesListTitle,
                style: AppTypography.title,
              ),
              const SizedBox(height: AppSpacing.s12),
              Expanded(child: _buildBalancesList(l10n)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBalancesList(AppLocalizations l10n) {
    final balancesAsync = ref.watch(adminClientBalancesProvider);

    return balancesAsync.when(
      data: (balances) {
        if (balances.isEmpty) {
          return _EmptyState(
            title: l10n.adminBalancesEmptyTitle,
            description: l10n.adminBalancesEmptyDescription,
          );
        }
        return ListView.separated(
          itemCount: balances.length,
          separatorBuilder: (context, index) =>
              const SizedBox(height: AppSpacing.s12),
          itemBuilder: (context, index) {
            final summary = balances[index];
            return AdminClientBalanceCard(
              summary: summary,
              onAdjust: () => _openAdjustmentSheet(context, summary),
            );
          },
        );
      },
      loading: () => Center(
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
      error: (error, stackTrace) {
        developer.log(
          'Falha ao carregar saldos.',
          name: 'AdminBalancesScreen',
          error: error,
          stackTrace: stackTrace,
        );
        return _ErrorState(
          title: l10n.adminBalancesLoadErrorTitle,
          actionLabel: l10n.adminBalancesLoadErrorAction,
          onRetry: () => ref.invalidate(adminClientBalancesProvider),
        );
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
