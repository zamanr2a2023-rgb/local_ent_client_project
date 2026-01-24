import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_transport/l10n/app_localizations.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../providers/admin_balance_adjustments_provider.dart';
import '../widgets/admin_balance_adjustment_card.dart';

class AdminAuditLogScreen extends ConsumerWidget {
  const AdminAuditLogScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final adjustmentsAsync = ref.watch(adminBalanceAdjustmentsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l10n.adminAuditLogTitle),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.adminAuditLogHeadline,
                style: AppTypography.headline,
              ),
              const SizedBox(height: AppSpacing.s8),
              Text(
                l10n.adminAuditLogDescription,
                style: AppTypography.body,
              ),
              const SizedBox(height: AppSpacing.s24),
              Expanded(
                child: adjustmentsAsync.when(
                  data: (adjustments) {
                    if (adjustments.isEmpty) {
                      return _EmptyState(
                        title: l10n.adminAuditLogEmptyTitle,
                        description: l10n.adminAuditLogEmptyDescription,
                      );
                    }
                    return ListView.separated(
                      itemCount: adjustments.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: AppSpacing.s12),
                      itemBuilder: (context, index) {
                        return AdminBalanceAdjustmentCard(
                          adjustment: adjustments[index],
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
                          l10n.adminAuditLogLoadingMessage,
                          style: AppTypography.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  error: (error, stackTrace) {
                    developer.log(
                      'Falha ao carregar auditoria.',
                      name: 'AdminAuditLogScreen',
                      error: error,
                      stackTrace: stackTrace,
                    );
                    return _ErrorState(
                      title: l10n.adminAuditLogLoadErrorTitle,
                      actionLabel: l10n.adminAuditLogLoadErrorAction,
                      onRetry: () =>
                          ref.invalidate(adminBalanceAdjustmentsProvider),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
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
